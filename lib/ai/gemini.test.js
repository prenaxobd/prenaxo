import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

vi.mock('server-only', () => ({}));

import { listSupportedGeminiModels, testGeminiConnection } from './gemini';

const GEMINI_API = 'https://generativelanguage.googleapis.com/v1beta';
const apiKey = `AQ.${'k'.repeat(32)}`;
let fetchMock;

function jsonResponse(payload, status = 200) {
  return {
    ok: status >= 200 && status < 300,
    status,
    statusText: status === 200 ? 'OK' : 'Request failed',
    json: async () => payload,
  };
}

describe('Gemini REST adapter', () => {
  beforeEach(() => {
    fetchMock = vi.fn();
    vi.stubGlobal('fetch', fetchMock);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('loads supported models using the native endpoint and API-key header', async () => {
    fetchMock.mockResolvedValue(jsonResponse({
      models: [
        {
          name: 'models/gemini-current',
          displayName: 'Gemini Current',
          supportedGenerationMethods: ['generateContent'],
        },
        {
          name: 'models/gemini-embedding',
          displayName: 'Gemini Embedding',
          supportedGenerationMethods: ['embedContent'],
        },
      ],
    }));

    await expect(listSupportedGeminiModels(apiKey)).resolves.toEqual([
      {
        id: 'gemini-current',
        name: 'Gemini Current',
        inputTokenLimit: null,
        outputTokenLimit: null,
      },
    ]);

    const [url, options] = fetchMock.mock.calls[0];
    expect(url.toString()).toBe(`${GEMINI_API}/models?pageSize=100`);
    expect(options.method).toBe('GET');
    expect(options.headers).toEqual({
      Accept: 'application/json',
      'x-goog-api-key': apiKey,
    });
    expect(url.searchParams.has('key')).toBe(false);
  });

  it('follows model-list pagination', async () => {
    fetchMock
      .mockResolvedValueOnce(jsonResponse({
        models: [],
        nextPageToken: 'next-page',
      }))
      .mockResolvedValueOnce(jsonResponse({
        models: [{
          name: 'models/gemini-next',
          supportedGenerationMethods: ['generateContent'],
        }],
      }));

    await expect(listSupportedGeminiModels(apiKey)).resolves.toHaveLength(1);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls[1][0].searchParams.get('pageToken')).toBe('next-page');
  });

  it('tests the configured model using the API-key header and REST request body', async () => {
    fetchMock.mockResolvedValue(jsonResponse({
      candidates: [{
        content: { parts: [{ text: ' OK ' }] },
      }],
      usageMetadata: {
        promptTokenCount: 6,
        candidatesTokenCount: 1,
      },
    }));

    await expect(testGeminiConnection(apiKey, 'configured-model')).resolves.toEqual({
      text: 'OK',
      usage: { inputTokens: 6, outputTokens: 1 },
    });

    const [url, options] = fetchMock.mock.calls[0];
    expect(url.toString()).toBe(`${GEMINI_API}/models/configured-model:generateContent`);
    expect(options.method).toBe('POST');
    expect(options.headers).toEqual({
      Accept: 'application/json',
      'x-goog-api-key': apiKey,
      'Content-Type': 'application/json',
    });
    expect(options.headers.Authorization).toBeUndefined();
    expect(JSON.parse(options.body)).toEqual({
      contents: [{ role: 'user', parts: [{ text: 'Reply with the single word OK.' }] }],
      generationConfig: { maxOutputTokens: 8, temperature: 0 },
    });
  });

  it('preserves Google HTTP status and its raw JSON error object', async () => {
    const providerError = {
      code: 401,
      message: 'Authorization key is not active yet.',
      status: 'UNAUTHENTICATED',
    };
    fetchMock.mockResolvedValue(jsonResponse({ error: providerError }, 401));

    await expect(testGeminiConnection(apiKey, 'configured-model')).rejects.toMatchObject({
      providerStatus: 401,
      providerError,
    });
  });
});
