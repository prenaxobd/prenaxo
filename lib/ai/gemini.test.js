import { beforeEach, describe, expect, it, vi } from 'vitest';

const { listModels, generateContent } = vi.hoisted(() => ({
  listModels: vi.fn(),
  generateContent: vi.fn(),
}));

vi.mock('server-only', () => ({}));
vi.mock('@google/genai', () => ({
  GoogleGenAI: class {
    models = {
      list: listModels,
      generateContent,
    };
  },
}));

import { listSupportedGeminiModels, testGeminiConnection } from './gemini';

describe('Gemini SDK adapter', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('only offers models that advertise content generation', async () => {
    async function* models() {
      yield {
        name: 'models/gemini-current',
        displayName: 'Gemini Current',
        supportedActions: ['generateContent'],
      };
      yield {
        name: 'models/gemini-embedding',
        displayName: 'Gemini Embedding',
        supportedActions: ['embedContent'],
      };
    }
    listModels.mockResolvedValue(models());

    await expect(listSupportedGeminiModels('server-key')).resolves.toEqual([
      {
        id: 'gemini-current',
        name: 'Gemini Current',
        inputTokenLimit: null,
        outputTokenLimit: null,
      },
    ]);
    expect(listModels).toHaveBeenCalledWith({
      config: { pageSize: 100, httpOptions: { timeout: 20000 } },
    });
  });

  it('tests the configured model and reports provider-reported token usage', async () => {
    generateContent.mockResolvedValue({
      text: ' OK ',
      usageMetadata: {
        promptTokenCount: 6,
        candidatesTokenCount: 1,
      },
    });

    await expect(testGeminiConnection('server-key', 'configured-model')).resolves.toEqual({
      text: 'OK',
      usage: { inputTokens: 6, outputTokens: 1 },
    });
    expect(generateContent).toHaveBeenCalledWith(expect.objectContaining({
      model: 'configured-model',
      contents: 'Reply with the single word OK.',
      config: expect.objectContaining({
        maxOutputTokens: 8,
        temperature: 0,
      }),
    }));
  });
});
