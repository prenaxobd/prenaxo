import 'server-only';
import { GoogleGenAI } from '@google/genai';
import { createGeminiProviderError } from './errors';

function createClient(apiKey) {
  return new GoogleGenAI({ apiKey });
}

export async function listSupportedGeminiModels(apiKey) {
  try {
    const pager = await createClient(apiKey).models.list({
      config: { pageSize: 100, httpOptions: { timeout: 20000 } },
    });
    const models = [];

    for await (const model of pager) {
      if (!model.supportedActions?.includes('generateContent') || !model.name) continue;
      const id = model.name.replace(/^models\//, '');
      models.push({
        id,
        name: model.displayName || id,
        inputTokenLimit: model.inputTokenLimit || null,
        outputTokenLimit: model.outputTokenLimit || null,
      });
    }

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
    const response = await createClient(apiKey).models.generateContent({
      model: modelId,
      contents: prompt,
      config: {
        maxOutputTokens,
        temperature: 0,
        abortSignal: AbortSignal.timeout(timeoutMs),
      },
    });
    const text = response.text?.trim();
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
