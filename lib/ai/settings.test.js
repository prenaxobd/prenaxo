import { afterEach, describe, expect, it, vi } from 'vitest';

vi.mock('server-only', () => ({}));

import { serializeAISettings } from './settings';

const originalEncryptionKey = process.env.AI_ENCRYPTION_KEY;

afterEach(() => {
  if (originalEncryptionKey === undefined) {
    delete process.env.AI_ENCRYPTION_KEY;
  } else {
    process.env.AI_ENCRYPTION_KEY = originalEncryptionKey;
  }
});

describe('serialized AI settings', () => {
  it('only returns a masked key hint and never the stored ciphertext', () => {
    process.env.AI_ENCRYPTION_KEY = Buffer.alloc(32, 3).toString('base64');
    const response = serializeAISettings({
      encryptedApiKey: 'ciphertext-must-not-leak',
      keyLastFour: '1234',
      connectionStatus: 'CONNECTED',
      requestCount: 2,
      inputTokens: 7,
      outputTokens: 3,
    });

    expect(response.maskedApiKey).toBe('••••••••1234');
    expect(JSON.stringify(response)).not.toContain('ciphertext-must-not-leak');
    expect(response).not.toHaveProperty('encryptedApiKey');
  });
});
