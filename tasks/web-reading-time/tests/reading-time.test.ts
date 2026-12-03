import { describe, expect, it } from '@jest/globals';
import { formatReadingTime, readingTimeMinutes } from '~shared/lib/reading-time';

const words = (n: number) => Array.from({ length: n }, (_, i) => `w${i}`).join(' ');

describe('readingTimeMinutes', () => {
  it('is at least 1', () => {
    expect(readingTimeMinutes('')).toBe(1);
    expect(readingTimeMinutes('   \n ')).toBe(1);
    expect(readingTimeMinutes('one two three')).toBe(1);
  });

  it('reads 200 words per minute and rounds up', () => {
    expect(readingTimeMinutes(words(200))).toBe(1);
    expect(readingTimeMinutes(words(201))).toBe(2);
    expect(readingTimeMinutes(words(400))).toBe(2);
    expect(readingTimeMinutes(words(1001))).toBe(6);
  });

  it('ignores fenced code blocks', () => {
    const code = ['```ts', words(500), '```'].join('\n');
    expect(readingTimeMinutes(`${words(100)}\n${code}\n${words(100)}`)).toBe(1);
  });

  it('ignores an unclosed fence to the end of the text', () => {
    expect(readingTimeMinutes(`${words(10)}\n\`\`\`\n${words(900)}`)).toBe(1);
  });

  it('does not count markdown punctuation as words', () => {
    expect(readingTimeMinutes(`# ${words(199)}`)).toBe(1);
    expect(readingTimeMinutes(`- ${words(100)}\n- ${words(100)}\n> ${words(1)}`)).toBe(2);
    expect(readingTimeMinutes(`${words(100)} ** __ ## --- ${words(100)}`)).toBe(1);
  });

  it('counts the text of links and emphasis', () => {
    const text = `**${words(100)}** [${words(100)}](http://x.y) *z*`;
    // 100 + 100 + 1 link target + 1 = 202 words
    expect(readingTimeMinutes(text)).toBe(2);
  });

  it('splits words joined by punctuation', () => {
    expect(readingTimeMinutes(`${words(199)} well-known`)).toBe(2);
  });
});

describe('formatReadingTime', () => {
  it('formats minutes', () => {
    expect(formatReadingTime(1)).toBe('1 min read');
    expect(formatReadingTime(5)).toBe('5 min read');
  });
});
