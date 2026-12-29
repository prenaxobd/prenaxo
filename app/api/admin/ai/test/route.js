import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { decryptApiKey } from '@/lib/ai/encryption';
import { aiErrorResponse, createGeminiProviderError } from '@/lib/ai/errors';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import { AI_SETTINGS_ID, serializeAISettings } from '@/lib/ai/settings';
import { testGeminiConnection } from '@/lib/ai/gemini';

export const runtime = 'nodejs';

export async function POST() {
  let settings;
  let apiKey;
  let admin;

  try {
    admin = await requirePermission('settings.edit');
    await enforceAIRateLimit(admin.id, 'test');
    settings = await prisma.aIIntegrationSettings.findUnique({
      where: { id: AI_SETTINGS_ID },
    });
    if (!settings?.encryptedApiKey || !settings.modelId) {
      return Response.json(
        { error: 'Save a Gemini API key and supported model before testing the connection.' },
        { status: 409 }
      );
    }

    apiKey = decryptApiKey(settings.encryptedApiKey);
  } catch (error) {
    return aiErrorResponse(error);
  }

  let result;
  try {
    result = await testGeminiConnection(apiKey, settings.modelId);
  } catch (error) {
    const providerError = error?.isGeminiProviderError
      ? error
      : createGeminiProviderError(error);
    try {
      await prisma.aIIntegrationSettings.update({
        where: { id: AI_SETTINGS_ID },
        data: {
          connectionStatus: 'ERROR',
          lastConnectionTestAt: new Date(),
          lastConnectionError: providerError.message,
          requestCount: { increment: 1 },
          lastRequestAt: new Date(),
        },
      });
    } catch (persistenceError) {
      return aiErrorResponse(persistenceError);
    }
    return aiErrorResponse(providerError);
  }

  try {
    const updated = await prisma.aIIntegrationSettings.update({
      where: { id: AI_SETTINGS_ID },
      data: {
        connectionStatus: 'CONNECTED',
        lastConnectionTestAt: new Date(),
        lastConnectionError: null,
        requestCount: { increment: 1 },
        inputTokens: { increment: result.usage.inputTokens },
        outputTokens: { increment: result.usage.outputTokens },
        lastRequestAt: new Date(),
      },
    });

    return Response.json({
      message: `Gemini connection verified. Response: ${result.text}`,
      settings: serializeAISettings(updated),
    }, {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}
