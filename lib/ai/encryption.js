import 'server-only';
import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';

function getEncryptionKey() {
  const configuredKey = process.env.AI_ENCRYPTION_KEY?.trim();
  if (!configuredKey) throw new Error('AI_ENCRYPTION_KEY_NOT_CONFIGURED');

  let key;
  if (/^[\da-f]{64}$/i.test(configuredKey)) {
    key = Buffer.from(configuredKey, 'hex');
  } else {
    if (!/^[A-Za-z\d+/]+={0,2}$/.test(configuredKey)) {
      throw new Error('AI_ENCRYPTION_KEY_INVALID');
    }
    key = Buffer.from(configuredKey, 'base64');
    if (key.toString('base64') !== configuredKey) {
      throw new Error('AI_ENCRYPTION_KEY_INVALID');
    }
  }

  if (key.length !== 32) throw new Error('AI_ENCRYPTION_KEY_INVALID');
  return key;
}

export function isEncryptionKeyConfigured() {
  try {
    getEncryptionKey();
    return true;
  } catch {
    return false;
  }
}

export function encryptApiKey(apiKey) {
  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', getEncryptionKey(), iv);
  const encrypted = Buffer.concat([
    cipher.update(apiKey, 'utf8'),
    cipher.final(),
  ]);
  const authTag = cipher.getAuthTag();

  return [
    'v1',
    iv.toString('base64url'),
    authTag.toString('base64url'),
    encrypted.toString('base64url'),
  ].join('.');
}

export function decryptApiKey(encryptedApiKey) {
  const [version, encodedIv, encodedAuthTag, encodedData, ...extra] =
    String(encryptedApiKey || '').split('.');
  if (
    version !== 'v1' ||
    !encodedIv ||
    !encodedAuthTag ||
    !encodedData ||
    extra.length
  ) {
    throw new Error('AI_ENCRYPTED_KEY_INVALID');
  }

  try {
    const decipher = createDecipheriv(
      'aes-256-gcm',
      getEncryptionKey(),
      Buffer.from(encodedIv, 'base64url')
    );
    decipher.setAuthTag(Buffer.from(encodedAuthTag, 'base64url'));
    return Buffer.concat([
      decipher.update(Buffer.from(encodedData, 'base64url')),
      decipher.final(),
    ]).toString('utf8');
  } catch (error) {
    if (error?.message === 'AI_ENCRYPTION_KEY_NOT_CONFIGURED' || error?.message === 'AI_ENCRYPTION_KEY_INVALID') {
      throw error;
    }
    throw new Error('AI_ENCRYPTED_KEY_DECRYPTION_FAILED');
  }
}
