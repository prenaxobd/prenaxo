import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { AI_FEATURES } from '@/lib/ai/features';
import { decryptApiKey, encryptApiKey, isEncryptionKeyConfigured } from '@/lib/ai/encryption';
import { aiErrorResponse } from '@/lib/ai/errors';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import { AI_SETTINGS_ID, serializeAISettings } from '@/lib/ai/settings';
import { listSupportedGeminiModels } from '@/lib/ai/gemini';

export const runtime = 'nodejs';

const featureSchema = z.object(
  Object.fromEntries(AI_FEATURES.map(({ id }) => [id, z.boolean()]))
).strict();

const updateSchema = z.object({
  provider: z.literal('GEMINI'),
  modelId: z.string().min(1).max(191),
  apiKey: z.string().trim().min(20).max(256).optional(),
  features: featureSchema,
}).strict();

export async function GET() {
  try {
    await requirePermission('settings.view');
    const record = await prisma.aIIntegrationSettings.findUnique({
      where: { id: AI_SETTINGS_ID },
    });
    return Response.json(serializeAISettings(record), {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}

export async function PUT(request) {
  try {
    const admin = await requirePermission('settings.edit');
    const input = updateSchema.parse(await request.json());
    const current = await prisma.aIIntegrationSettings.findUnique({
      where: { id: AI_SETTINGS_ID },
    });

    if (input.apiKey && !isEncryptionKeyConfigured()) {
      throw new Error(
        process.env.AI_ENCRYPTION_KEY ? 'AI_ENCRYPTION_KEY_INVALID' : 'AI_ENCRYPTION_KEY_NOT_CONFIGURED'
      );
    }

    const apiKey = input.apiKey
      || (current?.encryptedApiKey ? decryptApiKey(current.encryptedApiKey) : null);
    if (!apiKey) {
      return Response.json(
        { error: 'Enter a Gemini API key before saving the configuration.' },
        { status: 400 }
      );
    }

    await enforceAIRateLimit(admin.id, 'settings');
    const models = await listSupportedGeminiModels(apiKey);
    if (!models.some(model => model.id === input.modelId)) {
      return Response.json(
        { error: 'Choose a model currently supported by this Gemini API key.' },
        { status: 400 }
      );
    }

    const credentialChanged = Boolean(input.apiKey)
      || !current?.encryptedApiKey
      || current.modelId !== input.modelId;
    const encryptedApiKey = input.apiKey
      ? encryptApiKey(input.apiKey)
      : current.encryptedApiKey;
    const record = await prisma.aIIntegrationSettings.upsert({
      where: { id: AI_SETTINGS_ID },
      create: {
        id: AI_SETTINGS_ID,
        provider: input.provider,
        modelId: input.modelId,
        encryptedApiKey,
        keyLastFour: apiKey.slice(-4),
        featureSettings: input.features,
        connectionStatus: 'NOT_TESTED',
        lastConnectionTestAt: null,
        lastConnectionError: null,
      },
      update: {
        provider: input.provider,
        modelId: input.modelId,
        encryptedApiKey,
        keyLastFour: apiKey.slice(-4),
        featureSettings: input.features,
        ...(credentialChanged
          ? {
              connectionStatus: 'NOT_TESTED',
              lastConnectionTestAt: null,
              lastConnectionError: null,
            }
          : {}),
      },
    });

    return Response.json(serializeAISettings(record), {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}

export async function DELETE() {
  try {
    await requirePermission('settings.edit');
    const record = await prisma.aIIntegrationSettings.updateMany({
      where: { id: AI_SETTINGS_ID },
      data: {
        encryptedApiKey: null,
        keyLastFour: null,
        connectionStatus: 'NOT_CONFIGURED',
        lastConnectionTestAt: null,
        lastConnectionError: null,
      },
    });

    if (!record.count) {
      return Response.json(serializeAISettings(null));
    }

    const updated = await prisma.aIIntegrationSettings.findUnique({
      where: { id: AI_SETTINGS_ID },
    });
    return Response.json(serializeAISettings(updated), {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}
