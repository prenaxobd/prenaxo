import { beforeEach, describe, expect, it, vi } from 'vitest';
import { decryptRefreshToken, encryptRefreshToken } from './encryption';

vi.mock('server-only', () => ({}));

describe('Search Console refresh-token encryption', () => {
  beforeEach(() => {
    process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY =
      Buffer.alloc(32, 7).toString('base64');
  });

  it('encrypts tokens with authenticated encryption and round-trips them', () => {
    const encrypted = encryptRefreshToken('google-refresh-token');
    expect(encrypted).toMatch(/^v1\./);
    expect(encrypted).not.toContain('google-refresh-token');
    expect(decryptRefreshToken(encrypted)).toBe('google-refresh-token');
  });

  it('uses a fresh nonce and rejects tampered ciphertext', () => {
    const first = encryptRefreshToken('google-refresh-token');
    const second = encryptRefreshToken('google-refresh-token');
    expect(first).not.toBe(second);

    const parts = first.split('.');
    parts[3] = `${parts[3][0] === 'A' ? 'B' : 'A'}${parts[3].slice(1)}`;
    expect(() => decryptRefreshToken(parts.join('.'))).toThrow(
      'The Search Console credential cannot be decrypted. Check the encryption key or reconnect.'
    );
  });

  it('requires a valid server encryption key', () => {
    process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY = Buffer.alloc(16).toString('base64');
    expect(() => encryptRefreshToken('google-refresh-token')).toThrow(
      'GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY must encode exactly 32 bytes.'
    );
  });
});
