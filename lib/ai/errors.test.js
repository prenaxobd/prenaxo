import { describe, expect, it } from 'vitest';
import { classifyGeminiError } from './errors';

describe('Gemini connection error classification', () => {
  it('distinguishes invalid credentials from quota exhaustion', () => {
    expect(classifyGeminiError({
      status: 400,
      message: 'API key not valid. Please pass a valid API key.',
    }).code).toBe('INVALID_API_KEY');
    expect(classifyGeminiError({
      status: 429,
      code: 'RESOURCE_EXHAUSTED',
      message: 'quota exceeded',
    }).code).toBe('QUOTA_EXCEEDED');
  });

  it('reports provider throttling and network failures separately', () => {
    expect(classifyGeminiError({
      status: 429,
      message: 'Too many requests',
    }).code).toBe('RATE_LIMITED');
    expect(classifyGeminiError({
      name: 'TypeError',
      message: 'fetch failed: ECONNRESET',
    }).code).toBe('NETWORK_ERROR');
  });
});
