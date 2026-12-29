import { afterEach, describe, expect, it, vi } from 'vitest';
vi.mock('server-only', () => ({}));
import { decryptApiKey, encryptApiKey } from './encryption';

const originalEncryptionKey = process.env.AI_ENCRYPTION_KEY;

afterEach(() => {
  if (originalEncryptionKey === undefined) {
    delete process.env.AI_ENCRYPTION_KEY;
  } else {
    process.env.AI_ENCRYPTION_KEY = originalEncryptionKey;
  }
});

describe('AI API key encryption', () => {
  it('encrypts keys with randomized AES-GCM ciphertext and decrypts them', () => {
    process.env.AI_ENCRYPTION_KEY = Buffer.alloc(32, 7).toString('base64');

    const first = encryptApiKey('gemini-test-key');
    const second = encryptApiKey('gemini-test-key');

    expect(first).not.toBe(second);
    expect(first).not.toContain('gemini-test-key');
    expect(decryptApiKey(first)).toBe('gemini-test-key');
  });

  it('fails closed when the deployment encryption key is missing', () => {
    delete process.env.AI_ENCRYPTION_KEY;

    expect(() => encryptApiKey('gemini-test-key')).toThrow(
      'AI_ENCRYPTION_KEY_NOT_CONFIGURED'
    );
  });

  it('rejects tampered encrypted values', () => {
    process.env.AI_ENCRYPTION_KEY = Buffer.alloc(32, 7).toString('base64');
    const encrypted = encryptApiKey('gemini-test-key');
    const parts = encrypted.split('.');
    parts[3] = Buffer.from('tampered').toString('base64url');

    expect(() => decryptApiKey(parts.join('.'))).toThrow(
      'AI_ENCRYPTED_KEY_DECRYPTION_FAILED'
    );
  });
});
