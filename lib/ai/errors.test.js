import { describe, expect, it } from 'vitest';
import { aiErrorResponse, classifyGeminiError, createGeminiProviderError } from './errors';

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

  it('returns the upstream HTTP status and raw Google error object', async () => {
    const providerError = {
      code: 401,
      message: 'Authorization key is not active yet.',
      status: 'UNAUTHENTICATED',
    };
    const error = createGeminiProviderError({
      status: 401,
      providerStatus: 401,
      providerError,
      message: providerError.message,
    });
    const response = aiErrorResponse(error);

    expect(await response.json()).toMatchObject({
      providerStatus: 401,
      providerError,
    });
  });
});
