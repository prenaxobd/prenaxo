import { beforeEach, describe, expect, it, vi } from 'vitest';

const mocks = vi.hoisted(() => ({
  findSettings: vi.fn(),
  updateSettings: vi.fn(),
  getUserPermissions: vi.fn(),
  decryptApiKey: vi.fn(),
  enforceAIRateLimit: vi.fn(),
  generateGeminiContent: vi.fn(),
}));

vi.mock('server-only', () => ({}));
vi.mock('../admin', () => ({
  getUserPermissions: mocks.getUserPermissions,
}));
vi.mock('../prisma', () => ({
  prisma: {
    aIIntegrationSettings: {
      findUnique: mocks.findSettings,
      update: mocks.updateSettings,
    },
  },
}));
vi.mock('./encryption', () => ({
  decryptApiKey: mocks.decryptApiKey,
}));
vi.mock('./rate-limit', () => ({
  enforceAIRateLimit: mocks.enforceAIRateLimit,
}));
vi.mock('./gemini', () => ({
  generateGeminiContent: mocks.generateGeminiContent,
}));

import { generateAIContent } from './service';

const configuredSettings = {
  provider: 'GEMINI',
  modelId: 'account-supported-model',
  encryptedApiKey: 'ciphertext',
  connectionStatus: 'CONNECTED',
  featureSettings: { productSeo: true },
};

describe('central AI generation service', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.getUserPermissions.mockResolvedValue(new Set(['seo.edit']));
    mocks.findSettings.mockResolvedValue(configuredSettings);
    mocks.decryptApiKey.mockReturnValue('decrypted-server-key');
    mocks.generateGeminiContent.mockResolvedValue({
      text: 'Editable draft',
      usage: { inputTokens: 8, outputTokens: 4 },
    });
    mocks.updateSettings.mockResolvedValue({});
  });

  it('blocks disabled features before contacting Gemini', async () => {
    mocks.findSettings.mockResolvedValue({
      ...configuredSettings,
      featureSettings: { productSeo: false },
    });

    await expect(generateAIContent({
      adminId: 'admin-1',
      feature: 'productSeo',
      prompt: 'Create a product SEO draft.',
    })).rejects.toThrow('AI_FEATURE_DISABLED');

    expect(mocks.generateGeminiContent).not.toHaveBeenCalled();
    expect(mocks.updateSettings).not.toHaveBeenCalled();
  });

  it('enforces feature permissions and connected status', async () => {
    mocks.getUserPermissions.mockResolvedValue(new Set(['products.edit']));

    await expect(generateAIContent({
      adminId: 'admin-1',
      feature: 'productSeo',
      prompt: 'Create a product SEO draft.',
    })).rejects.toThrow('PERMISSION_REQUIRED');
    expect(mocks.findSettings).not.toHaveBeenCalled();

    mocks.getUserPermissions.mockResolvedValue(new Set(['seo.edit']));
    mocks.findSettings.mockResolvedValue({
      ...configuredSettings,
      connectionStatus: 'NOT_TESTED',
    });

    await expect(generateAIContent({
      adminId: 'admin-1',
      feature: 'productSeo',
      prompt: 'Create a product SEO draft.',
    })).rejects.toThrow('AI_CONNECTION_NOT_TESTED');
    expect(mocks.generateGeminiContent).not.toHaveBeenCalled();
  });

  it('uses the selected provider model and records actual token usage', async () => {
    await expect(generateAIContent({
      adminId: 'admin-1',
      feature: 'productSeo',
      prompt: '  Create a product SEO draft.  ',
      maxOutputTokens: 512,
    })).resolves.toEqual({
      provider: 'GEMINI',
      modelId: 'account-supported-model',
      text: 'Editable draft',
      usage: { inputTokens: 8, outputTokens: 4 },
    });

    expect(mocks.enforceAIRateLimit).toHaveBeenCalledWith('admin-1', 'generate');
    expect(mocks.decryptApiKey).toHaveBeenCalledWith('ciphertext');
    expect(mocks.generateGeminiContent).toHaveBeenCalledWith({
      apiKey: 'decrypted-server-key',
      modelId: 'account-supported-model',
      prompt: 'Create a product SEO draft.',
      maxOutputTokens: 512,
    });
    expect(mocks.updateSettings).toHaveBeenCalledWith(expect.objectContaining({
      data: expect.objectContaining({
        requestCount: { increment: 1 },
        inputTokens: { increment: 8 },
        outputTokens: { increment: 4 },
      }),
    }));
  });
});
