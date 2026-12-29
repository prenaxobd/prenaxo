import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { aiErrorResponse } from '@/lib/ai/errors';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import { AI_SETTINGS_ID } from '@/lib/ai/settings';
import { decryptApiKey } from '@/lib/ai/encryption';
import { listSupportedGeminiModels } from '@/lib/ai/gemini';

export const runtime = 'nodejs';

const apiKeySchema = z.object({
  apiKey: z.string().trim().min(20).max(256),
}).strict();

async function respondWithModels(adminId, apiKey) {
  await enforceAIRateLimit(adminId, 'models');
  const models = await listSupportedGeminiModels(apiKey);
  return Response.json({ models }, {
    headers: { 'Cache-Control': 'no-store' },
  });
}

export async function GET() {
  try {
    const admin = await requirePermission('settings.view');
    const settings = await prisma.aIIntegrationSettings.findUnique({
      where: { id: AI_SETTINGS_ID },
      select: { encryptedApiKey: true },
    });
    if (!settings?.encryptedApiKey) {
      return Response.json(
        { error: 'Enter and save a Gemini API key before loading its models.' },
        { status: 409 }
      );
    }
    return await respondWithModels(admin.id, decryptApiKey(settings.encryptedApiKey));
  } catch (error) {
    return aiErrorResponse(error);
  }
}

export async function POST(request) {
  try {
    const admin = await requirePermission('settings.edit');
    const { apiKey } = apiKeySchema.parse(await request.json());
    return await respondWithModels(admin.id, apiKey);
  } catch (error) {
    return aiErrorResponse(error);
  }
}
