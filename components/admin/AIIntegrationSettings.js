'use client';

import { useEffect, useRef, useState } from 'react';
import styles from './AIIntegrationSettings.module.css';

const initialState = {
  provider: 'GEMINI',
  modelId: '',
  hasApiKey: false,
  maskedApiKey: '',
  features: {},
  connectionStatus: 'NOT_CONFIGURED',
  lastConnectionTestAt: null,
  lastConnectionError: null,
  encryptionConfigured: false,
  usage: {
    requestCount: 0,
    inputTokens: 0,
    outputTokens: 0,
    lastRequestAt: null,
  },
};

const featureLabels = [
  ['productSeo', 'Product SEO generation'],
  ['productDescription', 'Product description generation'],
  ['bilingualContent', 'Bengali / English content generation'],
  ['facebookAdCopy', 'Facebook ad copy generation'],
  ['productTitleOptimization', 'Product title optimization'],
  ['marketingContent', 'Marketing content generation'],
];

function formatDate(value) {
  if (!value) return 'Not yet';
  return new Date(value).toLocaleString();
}

function statusLabel(status) {
  if (status === 'CONNECTED') return 'Connected';
  if (status === 'ERROR') return 'Connection error';
  if (status === 'NOT_TESTED') return 'Not tested';
  return 'Not connected';
}

function getErrorMessage(data, fallback) {
  const message = data.error || fallback;
  if (!Number.isInteger(data.providerStatus)) return message;
  const details = data.providerError === undefined
    ? ''
    : `: ${JSON.stringify(data.providerError)}`;
  return `${message} (Google HTTP ${data.providerStatus}${details})`;
}

export default function AIIntegrationSettings({ canEdit }) {
  const apiKeyInput = useRef(null);
  const [settings, setSettings] = useState(initialState);
  const [models, setModels] = useState([]);
  const [modelId, setModelId] = useState('');
  const [features, setFeatures] = useState({});
  const [busyAction, setBusyAction] = useState('');
  const [message, setMessage] = useState(null);

  useEffect(() => {
    let active = true;

    async function loadSettings() {
      try {
        const response = await fetch('/api/admin/ai/settings', {
          cache: 'no-store',
        });
        const data = await response.json();
        if (!response.ok) throw new Error(getErrorMessage(data, 'Unable to load AI settings.'));
        if (!active) return;
        setSettings(data);
        setModelId(data.modelId || '');
        setFeatures(data.features || {});
        if (data.hasApiKey) {
          const modelsResponse = await fetch('/api/admin/ai/models', {
            cache: 'no-store',
          });
          const modelsData = await modelsResponse.json();
          if (!active) return;
          if (!modelsResponse.ok) {
            setMessage({
              type: 'error',
              text: getErrorMessage(modelsData, 'Unable to load supported models.'),
            });
          } else {
            setModels(modelsData.models);
            if (!modelsData.models.some(model => model.id === data.modelId)) {
              setModelId('');
            }
          }
        }
      } catch (error) {
        if (active) setMessage({ type: 'error', text: error.message });
      }
    }

    loadSettings();
    return () => {
      active = false;
    };
  }, []);

  async function requestJson(url, options = {}) {
    const response = await fetch(url, {
      ...options,
      headers: {
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
        ...options.headers,
      },
    });
    const data = await response.json();
    if (!response.ok) {
      throw new Error(getErrorMessage(data, 'The request could not be completed.'));
    }
    return data;
  }

  async function loadModels() {
    setBusyAction('models');
    setMessage(null);
    try {
      const unsavedKey = apiKeyInput.current?.value.trim();
      const data = await requestJson('/api/admin/ai/models', {
        method: unsavedKey ? 'POST' : 'GET',
        ...(unsavedKey ? { body: JSON.stringify({ apiKey: unsavedKey }) } : {}),
      });
      setModels(data.models);
      setModelId(current =>
        data.models.some(model => model.id === current)
          ? current
          : data.models[0]?.id || ''
      );
      setMessage({ type: 'success', text: `${data.models.length} supported models loaded.` });
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setBusyAction('');
    }
  }

  async function saveSettings(event) {
    event.preventDefault();
    if (!modelId) {
      setMessage({ type: 'error', text: 'Load and select a Gemini model before saving.' });
      return;
    }

    setBusyAction('save');
    setMessage(null);
    try {
      const apiKey = apiKeyInput.current?.value.trim();
      const data = await requestJson('/api/admin/ai/settings', {
        method: 'PUT',
        body: JSON.stringify({
          provider: 'GEMINI',
          modelId,
          features,
          ...(apiKey ? { apiKey } : {}),
        }),
      });
      setSettings(data);
      setFeatures(data.features);
      setModelId(data.modelId);
      if (apiKeyInput.current) apiKeyInput.current.value = '';
      setMessage({ type: 'success', text: 'AI configuration saved. Test the connection to verify it.' });
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setBusyAction('');
    }
  }

  async function testConnection() {
    setBusyAction('test');
    setMessage(null);
    try {
      const data = await requestJson('/api/admin/ai/test', { method: 'POST' });
      setSettings(data.settings);
      setMessage({ type: 'success', text: data.message });
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
      try {
        const data = await requestJson('/api/admin/ai/settings', {
          cache: 'no-store',
        });
        setSettings(data);
      } catch {
        // Keep the original connection error visible.
      }
    } finally {
      setBusyAction('');
    }
  }

  async function disconnect() {
    if (!window.confirm('Disconnect Gemini and remove the saved API key?')) return;
    setBusyAction('disconnect');
    setMessage(null);
    try {
      const data = await requestJson('/api/admin/ai/settings', {
        method: 'DELETE',
      });
      setSettings(data);
      setModels([]);
      if (apiKeyInput.current) apiKeyInput.current.value = '';
      setMessage({ type: 'success', text: 'Gemini API key disconnected.' });
    } catch (error) {
      setMessage({ type: 'error', text: error.message });
    } finally {
      setBusyAction('');
    }
  }

  function toggleFeature(featureId) {
    setFeatures(current => ({ ...current, [featureId]: !current[featureId] }));
  }

  const isBusy = Boolean(busyAction);

  return (
    <div className={styles.workspace}>
      <section className={styles.card}>
        <div className={styles.cardHeading}>
          <div>
            <span className={styles.kicker}>PROVIDER CONNECTION</span>
            <h2>Google Gemini</h2>
            <p>Provider credentials stay on the server and are encrypted before storage.</p>
          </div>
          <span
            className={`${styles.status} ${settings.connectionStatus === 'CONNECTED' ? styles.connected : ''} ${settings.connectionStatus === 'ERROR' ? styles.failed : ''}`}
            role="status"
          >
            <span aria-hidden="true" />
            {statusLabel(settings.connectionStatus)}
          </span>
        </div>

        {!settings.encryptionConfigured && (
          <div className={styles.warning} role="alert">
            Configure the server-side <code>AI_ENCRYPTION_KEY</code> secret before
            saving a Gemini key. Key storage is disabled until then.
          </div>
        )}

        <form className={styles.form} onSubmit={saveSettings}>
          <label>
            AI provider
            <select value="GEMINI" disabled aria-label="AI provider">
              <option value="GEMINI">Google Gemini</option>
            </select>
            <small>Gemini is the first supported provider.</small>
          </label>

          <label>
            Gemini API key
            <input
              ref={apiKeyInput}
              type="password"
              name="geminiApiKey"
              autoComplete="new-password"
              placeholder={settings.hasApiKey ? settings.maskedApiKey : 'Paste your Gemini API key'}
              maxLength={256}
              disabled={isBusy || !canEdit}
              aria-describedby="ai-key-help"
            />
            <small id="ai-key-help">
              {settings.hasApiKey
                ? `A key is saved (${settings.maskedApiKey}). Enter a new key only to replace it.`
                : 'The key is never returned by the API or stored in browser storage.'}
            </small>
          </label>

          <div className={styles.modelRow}>
            <label>
              Gemini model
              <select
                value={modelId}
                onChange={event => setModelId(event.target.value)}
                disabled={isBusy || !canEdit || models.length === 0}
                required
              >
                <option value="">
                  {models.length ? 'Select a supported model' : 'Load models to choose'}
                </option>
                {models.map(model => (
                  <option value={model.id} key={model.id}>
                    {model.name} ({model.id})
                  </option>
                ))}
              </select>
              <small>Options are loaded from models available to this API key.</small>
            </label>
            <button
              className={styles.secondaryButton}
              type="button"
              onClick={loadModels}
              disabled={isBusy || !canEdit}
            >
              {busyAction === 'models' ? 'Loading…' : 'Load supported models'}
            </button>
          </div>

          <div className={styles.actions}>
            <button
              className={styles.primaryButton}
              type="submit"
              disabled={isBusy || !canEdit || !settings.encryptionConfigured}
            >
              {busyAction === 'save' ? 'Saving…' : 'Save configuration'}
            </button>
            <button
              className={styles.secondaryButton}
              type="button"
              onClick={testConnection}
              disabled={isBusy || !canEdit || !settings.encryptionConfigured || !settings.hasApiKey || !settings.modelId}
            >
              {busyAction === 'test' ? 'Testing…' : 'Test connection'}
            </button>
            {settings.hasApiKey && (
              <button
                className={styles.dangerButton}
                type="button"
                onClick={disconnect}
                disabled={isBusy || !canEdit}
              >
                {busyAction === 'disconnect' ? 'Disconnecting…' : 'Disconnect'}
              </button>
            )}
          </div>
        </form>

        {message && (
          <p className={`${styles.message} ${message.type === 'error' ? styles.errorMessage : styles.successMessage}`} role="status">
            {message.text}
          </p>
        )}
        {settings.lastConnectionError && (
          <p className={styles.lastError}>Last connection error: {settings.lastConnectionError}</p>
        )}
        <p className={styles.lastTest}>Last connection test: {formatDate(settings.lastConnectionTestAt)}</p>
      </section>

      <section className={styles.card}>
        <div className={styles.cardHeading}>
          <div>
            <span className={styles.kicker}>AUTOMATION CONTROLS</span>
            <h2>AI features</h2>
            <p>Features remain off by default and can be enabled independently.</p>
          </div>
        </div>
        <div className={styles.featureList}>
          {featureLabels.map(([id, label]) => (
            <label className={styles.feature} key={id}>
              <span>
                <strong>{label}</strong>
                <small>Allow this feature to use the configured provider.</small>
              </span>
              <input
                type="checkbox"
                checked={features[id] === true}
                onChange={() => toggleFeature(id)}
                disabled={isBusy || !canEdit}
                aria-label={`Enable ${label}`}
              />
            </label>
          ))}
        </div>
        <p className={styles.featureNote}>
          Feature switches are saved with the configuration. Generation workflows
          will use them when their phases are implemented.
        </p>
      </section>

      <section className={styles.card}>
        <div className={styles.cardHeading}>
          <div>
            <span className={styles.kicker}>RECORDED API ACTIVITY</span>
            <h2>Usage information</h2>
            <p>Counts are requests made by this application, not Google billing totals.</p>
          </div>
        </div>
        <div className={styles.usageGrid}>
          <div><strong>{settings.usage.requestCount.toLocaleString()}</strong><span>Requests</span></div>
          <div><strong>{settings.usage.inputTokens.toLocaleString()}</strong><span>Input tokens</span></div>
          <div><strong>{settings.usage.outputTokens.toLocaleString()}</strong><span>Output tokens</span></div>
          <div><strong>{formatDate(settings.usage.lastRequestAt)}</strong><span>Last request</span></div>
        </div>
      </section>
    </div>
  );
}
