import 'server-only';
import { getDefaultAIFeatures, normalizeAIFeatures } from './features';
import { isEncryptionKeyConfigured } from './encryption';

export const AI_SETTINGS_ID = 'default-ai-integration';

export function serializeAISettings(record) {
  const usage = {
    requestCount: record?.requestCount || 0,
    inputTokens: record?.inputTokens || 0,
    outputTokens: record?.outputTokens || 0,
    lastRequestAt: record?.lastRequestAt?.toISOString() || null,
  };

  return {
    provider: record?.provider || 'GEMINI',
    modelId: record?.modelId || '',
    hasApiKey: Boolean(record?.encryptedApiKey),
    maskedApiKey: record?.keyLastFour ? `••••••••${record.keyLastFour}` : '',
    features: record?.featureSettings
      ? normalizeAIFeatures(record.featureSettings)
      : getDefaultAIFeatures(),
    connectionStatus: record?.connectionStatus || 'NOT_CONFIGURED',
    lastConnectionTestAt: record?.lastConnectionTestAt?.toISOString() || null,
    lastConnectionError: record?.lastConnectionError || null,
    encryptionConfigured: isEncryptionKeyConfigured(),
    usage,
  };
}
