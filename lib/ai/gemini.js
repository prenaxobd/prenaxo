import 'server-only';
import { createGeminiProviderError } from './errors';

const GEMINI_API_BASE_URL = 'https://generativelanguage.googleapis.com/v1beta';

async function requestGemini(path, apiKey, { method = 'GET', body, timeoutMs = 20000 } = {}) {
  const url = new URL(path, `${GEMINI_API_BASE_URL}/`);
  const headers = {
    Accept: 'application/json',
    'x-goog-api-key': apiKey,
  };
  const request = {
    method,
    headers,
    cache: 'no-store',
    signal: AbortSignal.timeout(timeoutMs),
  };

  if (body !== undefined) {
    headers['Content-Type'] = 'application/json';
    request.body = JSON.stringify(body);
  }

  const response = await fetch(url, request);
  let payload;
  try {
    payload = await response.json();
  } catch {
    if (!response.ok) {
      throw Object.assign(new Error(response.statusText || 'Gemini request failed.'), {
        status: response.status,
        providerStatus: response.status,
      });
    }
    throw new Error('Gemini returned an invalid response.');
  }

  if (!response.ok) {
    throw Object.assign(
      new Error(payload?.error?.message || response.statusText || 'Gemini request failed.'),
      {
        status: response.status,
        providerStatus: response.status,
        providerError: payload?.error ?? payload,
      }
    );
  }

  return payload;
}

export async function listSupportedGeminiModels(apiKey) {
  try {
    const models = [];
    let pageToken;

    do {
      const params = new URLSearchParams({ pageSize: '100' });
      if (pageToken) params.set('pageToken', pageToken);
      const payload = await requestGemini(`models?${params}`, apiKey);

      for (const model of payload.models || []) {
        if (!model.supportedGenerationMethods?.includes('generateContent') || !model.name) continue;
        const id = model.name.replace(/^models\//, '');
        models.push({
          id,
          name: model.displayName || id,
          inputTokenLimit: model.inputTokenLimit || null,
          outputTokenLimit: model.outputTokenLimit || null,
        });
      }

      pageToken = payload.nextPageToken || null;
    } while (pageToken);

    return models.sort((first, second) => first.name.localeCompare(second.name));
  } catch (error) {
    throw createGeminiProviderError(error);
  }
}

export async function generateGeminiContent({
  apiKey,
  modelId,
  prompt,
  maxOutputTokens,
  timeoutMs = 30000,
}) {
  try {
    const response = await requestGemini(
      `models/${encodeURIComponent(modelId)}:generateContent`,
      apiKey,
      {
        method: 'POST',
        timeoutMs,
        body: {
          contents: [{ role: 'user', parts: [{ text: prompt }] }],
          generationConfig: {
            maxOutputTokens,
            temperature: 0,
          },
        },
      }
    );
    const text = response.candidates?.[0]?.content?.parts
      ?.map(part => part.text)
      .filter(Boolean)
      .join('')
      .trim();
    if (!text) throw new Error('Gemini returned no text from the connection test.');

    return {
      text,
      usage: {
        inputTokens: response.usageMetadata?.promptTokenCount || 0,
        outputTokens: response.usageMetadata?.candidatesTokenCount || 0,
      },
    };
  } catch (error) {
    throw createGeminiProviderError(error);
  }
}

export async function testGeminiConnection(apiKey, modelId) {
  return generateGeminiContent({
    apiKey,
    modelId,
    prompt: 'Reply with the single word OK.',
    maxOutputTokens: 8,
    timeoutMs: 20000,
  });
}
