export function classifyGeminiError(error) {
  const status = Number(error?.status || error?.statusCode || error?.code) || 0;
  const detail = [
    error?.message,
    error?.code,
    error?.cause?.message,
    error?.error?.message,
  ]
    .filter(Boolean)
    .join(' ')
    .toLowerCase();

  if (
    status === 401 ||
    status === 403 ||
    /api.?key.{0,30}(invalid|not valid|incorrect)|invalid.{0,30}api.?key|unauthorized/.test(detail)
  ) {
    return {
      code: 'INVALID_API_KEY',
      status: 400,
      message: 'Gemini rejected this API key. Check the key and its API access.',
    };
  }

  if (status === 429 || /quota|resource_exhausted|rate.?limit|too many requests/.test(detail)) {
    const quotaExceeded = /quota|billing|resource_exhausted/.test(detail);
    return {
      code: quotaExceeded ? 'QUOTA_EXCEEDED' : 'RATE_LIMITED',
      status: 429,
      message: quotaExceeded
        ? 'Gemini quota is exhausted for this API key. Review its Google AI Studio quota and billing limits.'
        : 'Gemini is rate limiting requests. Wait before trying again.',
    };
  }

  if (
    /fetch failed|network|econnreset|etimedout|enotfound|eai_again|socket hang up|timed out|timeout/.test(detail) ||
    error?.name === 'AbortError' ||
    error?.name === 'TimeoutError'
  ) {
    return {
      code: 'NETWORK_ERROR',
      status: 502,
      message: 'Could not reach Gemini. Check server network access and try again.',
    };
  }

  if (status === 400 || /model.{0,30}(not found|unsupported|invalid)/.test(detail)) {
    return {
      code: 'MODEL_UNAVAILABLE',
      status: 400,
      message: 'Gemini does not currently support this model for content generation. Refresh the model list.',
    };
  }

  return {
    code: 'GEMINI_ERROR',
    status: 502,
    message: 'Gemini could not complete the request. Review the API key, model, quota, and provider status.',
  };
}

export function aiErrorResponse(error) {
  if (error?.name === 'ZodError' && Array.isArray(error.issues)) {
    return Response.json(
      { error: error.issues.map(issue => issue.message).filter(Boolean).join(' ') },
      { status: 400 }
    );
  }

  if (error?.message === 'AUTHENTICATION_REQUIRED') {
    return Response.json({ error: 'Authentication required.' }, { status: 401 });
  }
  if (error?.name === 'SyntaxError') {
    return Response.json({ error: 'Invalid JSON request body.' }, { status: 400 });
  }
  if (error?.message === 'PERMISSION_REQUIRED') {
    return Response.json({ error: 'You do not have permission to perform this action.' }, { status: 403 });
  }
  if (error?.message === 'AI_RATE_LIMITED') {
    return Response.json(
      { error: 'Too many Gemini requests. Wait one minute before trying again.' },
      { status: 429 }
    );
  }
  if (error?.message === 'AI_FEATURE_DISABLED') {
    return Response.json(
      { error: 'This AI feature is disabled in Admin → Settings → AI Integration.' },
      { status: 403 }
    );
  }
  if (error?.message === 'AI_NOT_CONFIGURED') {
    return Response.json(
      { error: 'Connect and save a Gemini API key in AI Integration before generating content.' },
      { status: 503 }
    );
  }
  if (error?.message === 'AI_CONNECTION_NOT_TESTED') {
    return Response.json(
      { error: 'Test the saved Gemini connection successfully before generating content.' },
      { status: 409 }
    );
  }
  if (error?.message === 'AI_PROVIDER_UNSUPPORTED') {
    return Response.json(
      { error: 'The configured AI provider is not supported by this service.' },
      { status: 503 }
    );
  }
  if (error?.message === 'AI_FEATURE_INVALID' || error?.message === 'AI_INPUT_INVALID') {
    return Response.json({ error: 'The AI request is invalid.' }, { status: 400 });
  }
  if (error?.message === 'AI_RESPONSE_INVALID') {
    return Response.json(
      { error: 'Gemini returned SEO content in an unexpected format. Regenerate the draft.' },
      { status: 502 }
    );
  }
  if (error?.message === 'AI_ENCRYPTION_KEY_NOT_CONFIGURED') {
    return Response.json(
      { error: 'Configure the server-side AI_ENCRYPTION_KEY secret before saving AI credentials.' },
      { status: 503 }
    );
  }
  if (error?.message === 'AI_ENCRYPTION_KEY_INVALID') {
    return Response.json(
      { error: 'The server-side AI_ENCRYPTION_KEY must decode to exactly 32 bytes.' },
      { status: 503 }
    );
  }
  if (error?.message === 'AI_ENCRYPTED_KEY_DECRYPTION_FAILED' || error?.message === 'AI_ENCRYPTED_KEY_INVALID') {
    return Response.json(
      { error: 'The saved Gemini key cannot be decrypted. Verify AI_ENCRYPTION_KEY has not changed.' },
      { status: 503 }
    );
  }

  if (error?.isGeminiProviderError) {
    const responseBody = {
      error: error.message,
      code: error.code,
    };
    if (Number.isInteger(error.providerStatus)) {
      responseBody.providerStatus = error.providerStatus;
      if (error.providerError !== undefined) {
        responseBody.providerError = error.providerError;
      }
    }
    return Response.json(
      responseBody,
      { status: error.status }
    );
  }

  console.error('AI integration request failed', {
    errorName: error?.name || 'Error',
  });
  return Response.json({ error: 'AI integration request failed. Check server logs.' }, { status: 500 });
}

export function createGeminiProviderError(error) {
  const classified = classifyGeminiError(error);
  const providerError = new Error(classified.message);
  providerError.name = 'GeminiProviderError';
  providerError.isGeminiProviderError = true;
  providerError.code = classified.code;
  providerError.status = classified.status;
  if (Number.isInteger(error?.providerStatus ?? error?.status)) {
    providerError.providerStatus = error.providerStatus ?? error.status;
  }
  if (error?.providerError !== undefined) {
    providerError.providerError = error.providerError;
  }
  return providerError;
}
