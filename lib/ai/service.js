import 'server-only';
import { getUserPermissions } from '../admin';
import { prisma } from '../prisma';
import { decryptApiKey } from './encryption';
import { AI_FEATURES, AI_FEATURE_PERMISSIONS, normalizeAIFeatures } from './features';
import { generateGeminiContent } from './gemini';
import { enforceAIRateLimit } from './rate-limit';
import { AI_SETTINGS_ID } from './settings';

const providerAdapters = Object.freeze({
  GEMINI: generateGeminiContent,
});

export async function generateAIContent({
  adminId,
  feature,
  prompt,
  maxOutputTokens = 2048,
}) {
  if (!adminId) throw new Error('AUTHENTICATION_REQUIRED');
  if (!AI_FEATURES.some(item => item.id === feature)) {
    throw new Error('AI_FEATURE_INVALID');
  }
  if (typeof prompt !== 'string' || !prompt.trim() || prompt.length > 12000) {
    throw new Error('AI_INPUT_INVALID');
  }
  if (!Number.isInteger(maxOutputTokens) || maxOutputTokens < 1 || maxOutputTokens > 8192) {
    throw new Error('AI_INPUT_INVALID');
  }

  const permissions = await getUserPermissions(adminId);
  if (!AI_FEATURE_PERMISSIONS[feature].some(permission => permissions.has(permission))) {
    throw new Error('PERMISSION_REQUIRED');
  }

  await enforceAIRateLimit(adminId, 'generate');
  const settings = await prisma.aIIntegrationSettings.findUnique({
    where: { id: AI_SETTINGS_ID },
  });
  if (!settings?.encryptedApiKey) throw new Error('AI_NOT_CONFIGURED');
  if (settings.connectionStatus !== 'CONNECTED') {
    throw new Error('AI_CONNECTION_NOT_TESTED');
  }
  if (!normalizeAIFeatures(settings.featureSettings)[feature]) {
    throw new Error('AI_FEATURE_DISABLED');
  }

  const adapter = providerAdapters[settings.provider];
  if (!adapter) throw new Error('AI_PROVIDER_UNSUPPORTED');

  const apiKey = decryptApiKey(settings.encryptedApiKey);
  const requestedAt = new Date();
  let result;

  try {
    result = await adapter({
      apiKey,
      modelId: settings.modelId,
      prompt: prompt.trim(),
      maxOutputTokens,
    });
  } catch (error) {
    await prisma.aIIntegrationSettings.update({
      where: { id: AI_SETTINGS_ID },
      data: {
        requestCount: { increment: 1 },
        lastRequestAt: requestedAt,
      },
    });
    throw error;
  }

  const inputTokens = Number.isSafeInteger(result.usage?.inputTokens)
    ? result.usage.inputTokens
    : 0;
  const outputTokens = Number.isSafeInteger(result.usage?.outputTokens)
    ? result.usage.outputTokens
    : 0;

  await prisma.aIIntegrationSettings.update({
    where: { id: AI_SETTINGS_ID },
    data: {
      requestCount: { increment: 1 },
      inputTokens: { increment: inputTokens },
      outputTokens: { increment: outputTokens },
      lastRequestAt: requestedAt,
    },
  });

  return {
    provider: settings.provider,
    modelId: settings.modelId,
    text: result.text,
    usage: { inputTokens, outputTokens },
  };
}
