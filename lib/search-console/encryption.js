import 'server-only';
import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';
import { SearchConsoleError } from './common';

function getEncryptionKey() {
  const value = process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY?.trim();
  if (!value) {
    throw new SearchConsoleError(
      'ENCRYPTION_KEY_NOT_CONFIGURED',
      'Configure GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY on the server before connecting.',
      503
    );
  }

  let key;
  if (/^[\da-f]{64}$/i.test(value)) {
    key = Buffer.from(value, 'hex');
  } else {
    if (!/^[A-Za-z\d+/]+={0,2}$/.test(value)) {
      throw new SearchConsoleError(
        'ENCRYPTION_KEY_INVALID',
        'GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY must encode exactly 32 bytes.',
        503
      );
    }
    key = Buffer.from(value, 'base64');
    if (key.toString('base64') !== value) {
      throw new SearchConsoleError(
        'ENCRYPTION_KEY_INVALID',
        'GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY must encode exactly 32 bytes.',
        503
      );
    }
  }

  if (key.length !== 32) {
    throw new SearchConsoleError(
      'ENCRYPTION_KEY_INVALID',
      'GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY must encode exactly 32 bytes.',
      503
    );
  }
  return key;
}

export function isSearchConsoleEncryptionKeyConfigured() {
  try {
    getEncryptionKey();
    return true;
  } catch {
    return false;
  }
}

export function encryptRefreshToken(refreshToken) {
  if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
    throw new SearchConsoleError(
      'REFRESH_TOKEN_MISSING',
      'Google did not return a refresh token. Reconnect and approve offline access.'
    );
  }

  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', getEncryptionKey(), iv);
  const encrypted = Buffer.concat([
    cipher.update(refreshToken, 'utf8'),
    cipher.final(),
  ]);
  return [
    'v1',
    iv.toString('base64url'),
    cipher.getAuthTag().toString('base64url'),
    encrypted.toString('base64url'),
  ].join('.');
}

export function decryptRefreshToken(encryptedToken) {
  const [version, encodedIv, encodedTag, encodedData, ...extra] =
    String(encryptedToken || '').split('.');
  if (
    version !== 'v1' ||
    !encodedIv ||
    !encodedTag ||
    !encodedData ||
    extra.length
  ) {
    throw new SearchConsoleError(
      'ENCRYPTED_TOKEN_INVALID',
      'The stored Search Console credential is invalid. Reconnect the Google account.',
      503
    );
  }

  try {
    const decipher = createDecipheriv(
      'aes-256-gcm',
      getEncryptionKey(),
      Buffer.from(encodedIv, 'base64url')
    );
    decipher.setAuthTag(Buffer.from(encodedTag, 'base64url'));
    return Buffer.concat([
      decipher.update(Buffer.from(encodedData, 'base64url')),
      decipher.final(),
    ]).toString('utf8');
  } catch (error) {
    if (error instanceof SearchConsoleError) throw error;
    throw new SearchConsoleError(
      'ENCRYPTED_TOKEN_DECRYPTION_FAILED',
      'The Search Console credential cannot be decrypted. Check the encryption key or reconnect.',
      503
    );
  }
}
