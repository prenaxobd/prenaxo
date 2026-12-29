import { describe, expect, it, vi } from 'vitest';
import {
  getSearchAnalyticsDateRange,
  normalizeSearchConsoleProperty,
  SEARCH_CONSOLE_READONLY_SCOPE,
} from './common';

vi.mock('server-only', () => ({}));

describe('Search Console read-only configuration', () => {
  it('uses the exact read-only OAuth scope', () => {
    expect(SEARCH_CONSOLE_READONLY_SCOPE).toBe(
      'https://www.googleapis.com/auth/webmasters.readonly'
    );
  });

  it('normalizes URL-prefix and domain properties', () => {
    expect(normalizeSearchConsoleProperty('https://www.prenaxo.com'))
      .toBe('https://www.prenaxo.com/');
    expect(normalizeSearchConsoleProperty('sc-domain:Prenaxo.com'))
      .toBe('sc-domain:prenaxo.com');
  });

  it('rejects properties containing credentials, query strings, or fragments', () => {
    expect(() => normalizeSearchConsoleProperty('https://user:pass@example.com/'))
      .toThrow('Enter a valid Search Console property URL or sc-domain property.');
    expect(() => normalizeSearchConsoleProperty('https://example.com/?x=1'))
      .toThrow('Enter a valid Search Console property URL or sc-domain property.');
    expect(() => normalizeSearchConsoleProperty('sc-domain:example..com'))
      .toThrow('Enter a valid Search Console property URL or sc-domain property.');
  });

  it('builds a complete-date window and bounds requested days', () => {
    expect(getSearchAnalyticsDateRange(7, new Date('2026-12-29T12:00:00Z')))
      .toEqual({ startDate: '2026-12-20', endDate: '2026-12-26' });
    expect(getSearchAnalyticsDateRange(7, new Date('2026-12-29T02:00:00Z')))
      .toEqual({ startDate: '2026-12-19', endDate: '2026-12-25' });
    expect(() => getSearchAnalyticsDateRange(6)).toThrow(
      'Choose a date range between 7 and 90 days.'
    );
  });
});
