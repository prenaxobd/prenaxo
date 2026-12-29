'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import styles from './SearchConsoleDashboard.module.css';

async function readJson(response) {
  const payload = await response.json();
  if (!response.ok) {
    throw new Error(payload?.error || 'Google Search Console request failed.');
  }
  return payload;
}

function formatNumber(value, digits = 0) {
  return value !== null && value !== undefined && value !== '' && Number.isFinite(Number(value))
    ? new Intl.NumberFormat(undefined, {
        maximumFractionDigits: digits,
      }).format(Number(value))
    : '—';
}

function displayDate(value) {
  if (!value) return '—';
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? value : date.toLocaleString();
}

const callbackMessages = {
  access_denied: 'Google authorization was cancelled. No connection was changed.',
  invalid_state: 'The authorization session expired or could not be verified. Start again.',
  property_access: 'This Google account does not have access to the selected property.',
  refresh_token: 'Google did not return a refresh token. Try connecting again and approve offline access.',
  authorization_expired: 'Google authorization expired. Reconnect the account.',
  oauth_failed: 'Google could not complete the authorization. Check the OAuth client and redirect URI.',
};

export default function SearchConsoleDashboard({
  canEdit,
  initialPropertyUrl,
  products,
  callbackResult,
  callbackReason,
}) {
  const [status, setStatus] = useState(null);
  const [propertyUrl, setPropertyUrl] = useState(initialPropertyUrl);
  const [days, setDays] = useState('28');
  const [performance, setPerformance] = useState(null);
  const [sitemaps, setSitemaps] = useState(null);
  const [selectedProductId, setSelectedProductId] = useState(products[0]?.id || '');
  const [inspection, setInspection] = useState(null);
  const [busy, setBusy] = useState('');
  const [error, setError] = useState('');
  const [notice, setNotice] = useState(
    callbackResult === 'connected'
      ? 'Google Search Console is connected and the selected property was verified.'
      : callbackResult === 'error'
        ? callbackMessages[callbackReason] || callbackMessages.oauth_failed
        : ''
  );

  const loadStatus = useCallback(async () => {
    const result = await readJson(await fetch('/api/admin/seo/search-console/status', {
      cache: 'no-store',
    }));
    setStatus(result);
    setPropertyUrl(result.propertyUrl);
    return result;
  }, []);

  const loadReadData = useCallback(async selectedDays => {
    const [performanceResponse, sitemapResponse] = await Promise.all([
      fetch(`/api/admin/seo/search-console/performance?days=${selectedDays}`, {
        cache: 'no-store',
      }),
      fetch('/api/admin/seo/search-console/sitemaps', { cache: 'no-store' }),
    ]);
    const [performanceResult, sitemapResult] = await Promise.all([
      readJson(performanceResponse),
      readJson(sitemapResponse),
    ]);
    setPerformance(performanceResult);
    setSitemaps(sitemapResult);
  }, []);

  useEffect(() => {
    let active = true;
    fetch('/api/admin/seo/search-console/status', { cache: 'no-store' })
      .then(readJson)
      .then(result => {
        if (!active) return;
        setStatus(result);
        setPropertyUrl(result.propertyUrl);
        if (result.connected) {
          loadReadData(28).catch(loadError => {
            if (active) setError(loadError.message);
          });
        }
      })
      .catch(loadError => {
        if (active) setError(loadError.message);
      });
    return () => { active = false; };
  }, [loadReadData]);

  const totalQueryCount = useMemo(
    () => performance?.rows?.length || 0,
    [performance]
  );

  async function runConnectionTest() {
    setBusy('test');
    setError('');
    setNotice('');
    try {
      await readJson(await fetch('/api/admin/seo/search-console/test', {
        method: 'POST',
      }));
      setNotice('Connection verified against the configured Google Search Console property.');
      const currentStatus = await loadStatus();
      if (currentStatus.connected) await loadReadData(days);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy('');
    }
  }

  async function refreshData() {
    setBusy('refresh');
    setError('');
    try {
      await loadReadData(days);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy('');
    }
  }

  async function inspectProduct(event) {
    event.preventDefault();
    setBusy('inspect');
    setError('');
    setInspection(null);
    try {
      const result = await readJson(await fetch('/api/admin/seo/search-console/inspect', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ productId: selectedProductId }),
      }));
      setInspection(result);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy('');
    }
  }

  async function disconnect() {
    if (!window.confirm('Disconnect the Google Search Console account?')) return;
    setBusy('disconnect');
    setError('');
    setNotice('');
    try {
      await readJson(await fetch('/api/admin/seo/search-console/disconnect', {
        method: 'POST',
      }));
      setPerformance(null);
      setSitemaps(null);
      setInspection(null);
      setNotice('Google Search Console has been disconnected.');
      await loadStatus();
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy('');
    }
  }

  const indexStatus = inspection?.result?.inspectionResult?.indexStatusResult;
  const displayedRows = performance?.rows || [];

  return (
    <div className={styles.page}>
      <header className="admin-page-heading">
        <div>
          <div className="eyebrow">Visibility</div>
          <h1>Google Search Console</h1>
          <p className="muted">
            Read real search performance, inspect product URLs, and review Google-reported sitemaps.
          </p>
        </div>
      </header>

      {error && <div className={styles.alertError} role="alert">{error}</div>}
      {notice && <div className={styles.alertSuccess} role="status">{notice}</div>}

      <section className={styles.card} aria-labelledby="connection-title">
        <div className={styles.sectionHeading}>
          <div>
            <h2 id="connection-title">Connection</h2>
            <p className="muted">OAuth access is limited to Search Console read-only data.</p>
          </div>
          <span className={`${styles.badge} ${status?.connectionStatus === 'ERROR' ? styles.attention : status?.connected ? styles.connected : styles.disconnected}`}>
            {status?.connectionStatus === 'ERROR'
              ? 'Reconnect needed'
              : status?.connected
                ? 'Connected'
                : 'Not connected'}
          </span>
        </div>
        <div className={styles.connectionGrid}>
          <div className={styles.propertyField}>
            <label htmlFor="gsc-property">Search Console property</label>
            <input
              id="gsc-property"
              type="text"
              value={propertyUrl}
              onChange={event => setPropertyUrl(event.target.value)}
              maxLength={191}
              disabled={!canEdit || Boolean(busy)}
              placeholder="https://www.example.com/ or sc-domain:example.com"
            />
            <small>Use the exact URL-prefix or domain property added in Google Search Console.</small>
          </div>
          {canEdit && (
            <form method="post" action="/api/admin/seo/search-console/connect">
              <input type="hidden" name="propertyUrl" value={propertyUrl} />
              <button
                className="admin-primary-btn"
                type="submit"
                disabled={
                  Boolean(busy) ||
                  !propertyUrl.trim() ||
                  !status?.oauthConfigured ||
                  !status?.encryptionConfigured
                }
              >
                {status?.connected ? 'Update Google connection' : 'Connect Google'}
              </button>
            </form>
          )}
        </div>
        <div className={styles.connectionDetails}>
          <span>Granted scope: <code>{status?.grantedScope || 'Not granted'}</code></span>
          <span>Last connection test: {displayDate(status?.lastConnectionTestAt)}</span>
          {status?.lastConnectionError && <span className={styles.detailError}>{status.lastConnectionError}</span>}
        </div>
        {!status?.oauthConfigured && (
          <p className={styles.warning}>
            Set the Google OAuth client ID and secret, plus NEXTAUTH_URL, on the server before connecting.
          </p>
        )}
        {!status?.encryptionConfigured && (
          <p className={styles.warning}>
            GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY is not configured as a valid server-only 32-byte key.
          </p>
        )}
        {canEdit && status?.connected && (
          <div className={styles.actions}>
            <button
              className="admin-primary-btn"
              type="button"
              onClick={runConnectionTest}
              disabled={Boolean(busy)}
            >
              {busy === 'test' ? 'Testing…' : 'Test connection'}
            </button>
            <button
              className={styles.dangerButton}
              type="button"
              onClick={disconnect}
              disabled={Boolean(busy)}
            >
              {busy === 'disconnect' ? 'Disconnecting…' : 'Disconnect'}
            </button>
          </div>
        )}
        <p className={styles.scopeNote}>
          This integration does not request write access and cannot submit or delete sitemaps.
        </p>
      </section>

      {status?.connected && status.connectionStatus !== 'ERROR' && (
        <>
          <section className={styles.card} aria-labelledby="performance-title">
            <div className={styles.sectionHeading}>
              <div>
                <h2 id="performance-title">Search performance</h2>
                <p className="muted">
                  Search queries and metrics returned by Google Search Analytics.
                  {performance && ` ${performance.startDate} through ${performance.endDate}.`}
                </p>
              </div>
              <div className={styles.toolbar}>
                <label className={styles.selectLabel}>
                  Range
                  <select
                    value={days}
                    onChange={event => setDays(event.target.value)}
                    disabled={Boolean(busy)}
                  >
                    <option value="7">7 days</option>
                    <option value="28">28 days</option>
                    <option value="90">90 days</option>
                  </select>
                </label>
                <button
                  className="admin-primary-btn"
                  type="button"
                  onClick={refreshData}
                  disabled={Boolean(busy)}
                >
                  {busy === 'refresh' ? 'Loading…' : 'Refresh data'}
                </button>
              </div>
            </div>
            <div className={styles.tableWrap}>
              <table className={styles.table}>
                <thead>
                  <tr>
                    <th>Search query</th>
                    <th>Clicks</th>
                    <th>Impressions</th>
                    <th>CTR</th>
                    <th>Average position</th>
                  </tr>
                </thead>
                <tbody>
                  {displayedRows.map((row, index) => (
                    <tr key={`${row.keys?.[0] || 'query'}-${index}`}>
                      <td>{row.keys?.[0] || '—'}</td>
                      <td>{formatNumber(row.clicks)}</td>
                      <td>{formatNumber(row.impressions)}</td>
                      <td>{Number.isFinite(Number(row.ctr)) ? `${formatNumber(Number(row.ctr) * 100, 2)}%` : '—'}</td>
                      <td>{formatNumber(row.position, 2)}</td>
                    </tr>
                  ))}
                  {!displayedRows.length && (
                    <tr><td className={styles.empty} colSpan="5">Google returned no query rows for this date range.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
            <p className={styles.footnote}>
              Showing {totalQueryCount} Google-returned query rows (maximum 250). No keyword volume or difficulty is estimated.
            </p>
          </section>

          <section className={styles.card} aria-labelledby="inspection-title">
            <div className={styles.sectionHeading}>
              <div>
                <h2 id="inspection-title">Product URL inspection</h2>
                <p className="muted">Inspect a live product URL using Google’s URL Inspection API.</p>
              </div>
            </div>
            {products.length ? (
              <form className={styles.inspectForm} onSubmit={inspectProduct}>
                <label htmlFor="gsc-product">Product</label>
                <select
                  id="gsc-product"
                  value={selectedProductId}
                  onChange={event => setSelectedProductId(event.target.value)}
                  disabled={Boolean(busy)}
                >
                  {products.map(product => (
                    <option key={product.id} value={product.id}>{product.name}</option>
                  ))}
                </select>
                <button className="admin-primary-btn" type="submit" disabled={Boolean(busy)}>
                  {busy === 'inspect' ? 'Inspecting…' : 'Inspect URL'}
                </button>
              </form>
            ) : (
              <p className="muted">No active products are available to inspect.</p>
            )}
            {inspection && (
              <div className={styles.inspectionResult}>
                <p className={styles.inspectionUrl}>{inspection.inspectionUrl}</p>
                {indexStatus ? (
                  <dl className={styles.detailsGrid}>
                    <div><dt>Verdict</dt><dd>{indexStatus.verdict || 'Not reported'}</dd></div>
                    <div><dt>Indexing state</dt><dd>{indexStatus.indexingState || 'Not reported'}</dd></div>
                    <div><dt>Coverage</dt><dd>{indexStatus.coverageState || 'Not reported'}</dd></div>
                    <div><dt>Last crawl</dt><dd>{displayDate(indexStatus.lastCrawlTime)}</dd></div>
                    <div><dt>Page fetch</dt><dd>{indexStatus.pageFetchState || 'Not reported'}</dd></div>
                    <div><dt>Robots.txt</dt><dd>{indexStatus.robotsTxtState || 'Not reported'}</dd></div>
                    <div><dt>Google canonical</dt><dd>{indexStatus.googleCanonical || 'Not reported'}</dd></div>
                    <div><dt>User canonical</dt><dd>{indexStatus.userCanonical || 'Not reported'}</dd></div>
                  </dl>
                ) : (
                  <p className="muted">Google returned an inspection response without index status details.</p>
                )}
              </div>
            )}
          </section>

          <section className={styles.card} aria-labelledby="sitemaps-title">
            <div className={styles.sectionHeading}>
              <div>
                <h2 id="sitemaps-title">Sitemaps</h2>
                <p className="muted">Sitemaps currently reported by Google for this property.</p>
              </div>
            </div>
            <div className={styles.sitemapList}>
              {sitemaps?.sitemaps?.map((sitemap, index) => (
                <article className={styles.sitemapItem} key={`${sitemap.path || 'sitemap'}-${index}`}>
                  <strong>{sitemap.path || 'Sitemap path not reported'}</strong>
                  <dl className={styles.detailsGrid}>
                    <div><dt>Last submitted</dt><dd>{displayDate(sitemap.lastSubmitted)}</dd></div>
                    <div><dt>Last downloaded</dt><dd>{displayDate(sitemap.lastDownloaded)}</dd></div>
                    <div><dt>Pending</dt><dd>{sitemap.isPending ? 'Yes' : 'No'}</dd></div>
                    <div><dt>Warnings</dt><dd>{formatNumber(sitemap.warnings)}</dd></div>
                    <div><dt>Errors</dt><dd>{formatNumber(sitemap.errors)}</dd></div>
                  </dl>
                  {Array.isArray(sitemap.contents) && sitemap.contents.length > 0 && (
                    <p className={styles.sitemapContents}>
                      {sitemap.contents.map(item =>
                        `${item.type || 'Content'}: ${formatNumber(item.indexed)} indexed / ${formatNumber(item.submitted)} submitted`
                      ).join(' · ')}
                    </p>
                  )}
                </article>
              ))}
              {sitemaps && !sitemaps.sitemaps.length && (
                <p className={styles.empty}>Google returned no sitemaps for this property.</p>
              )}
              {!sitemaps && <p className={styles.empty}>Sitemap data has not been loaded yet.</p>}
            </div>
            <p className={styles.scopeNote}>
              Sitemap submission and deletion are unavailable with this read-only connection.
            </p>
          </section>
        </>
      )}
    </div>
  );
}
