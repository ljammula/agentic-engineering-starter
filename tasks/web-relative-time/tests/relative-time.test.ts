import { describe, expect, it } from '@jest/globals';
import { formatRelativeTime } from '~shared/lib/relative-time';

const now = new Date('2026-03-10T12:00:00.000Z');
const ago = (ms: number) => new Date(now.getTime() - ms).toISOString();
const SEC = 1000;
const MIN = 60 * SEC;
const HOUR = 60 * MIN;
const DAY = 24 * HOUR;

describe('formatRelativeTime', () => {
  it('says just now under a minute', () => {
    expect(formatRelativeTime(ago(0), now)).toBe('just now');
    expect(formatRelativeTime(ago(59 * SEC + 999), now)).toBe('just now');
  });

  it('counts minutes', () => {
    expect(formatRelativeTime(ago(60 * SEC), now)).toBe('1 minute ago');
    expect(formatRelativeTime(ago(2 * MIN + 30 * SEC), now)).toBe('2 minutes ago');
    expect(formatRelativeTime(ago(59 * MIN + 59 * SEC), now)).toBe('59 minutes ago');
  });

  it('counts hours', () => {
    expect(formatRelativeTime(ago(60 * MIN), now)).toBe('1 hour ago');
    expect(formatRelativeTime(ago(5 * HOUR + 59 * MIN), now)).toBe('5 hours ago');
    expect(formatRelativeTime(ago(23 * HOUR + 59 * MIN), now)).toBe('23 hours ago');
  });

  it('counts days', () => {
    expect(formatRelativeTime(ago(24 * HOUR), now)).toBe('1 day ago');
    expect(formatRelativeTime(ago(3 * DAY + 5 * HOUR), now)).toBe('3 days ago');
    expect(formatRelativeTime(ago(7 * DAY - 1), now)).toBe('6 days ago');
  });

  it('uses a UTC calendar date from 7 days on', () => {
    expect(formatRelativeTime(ago(7 * DAY), now)).toBe('Mar 3, 2026');
    expect(formatRelativeTime('2026-01-05T23:30:00Z', now)).toBe('Jan 5, 2026');
    expect(formatRelativeTime('2025-12-31T23:59:59Z', now)).toBe('Dec 31, 2025');
  });

  it('accepts a Date', () => {
    expect(formatRelativeTime(new Date(now.getTime() - 2 * HOUR), now)).toBe('2 hours ago');
  });

  it('treats a future date as just now', () => {
    expect(formatRelativeTime(new Date(now.getTime() + 5 * MIN), now)).toBe('just now');
    expect(formatRelativeTime('2030-01-01T00:00:00Z', now)).toBe('just now');
  });
});
