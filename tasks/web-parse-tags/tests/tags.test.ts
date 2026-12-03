import { describe, expect, it } from '@jest/globals';
import { parseTags } from '~shared/lib/tags';

describe('parseTags', () => {
  it('splits on commas and whitespace', () => {
    expect(parseTags('a, b  c,d\te\nf')).toEqual(['a', 'b', 'c', 'd', 'e', 'f']);
  });

  it('trims and lowercases', () => {
    expect(parseTags('  React,  TypeScript ')).toEqual(['react', 'typescript']);
  });

  it('drops empty entries', () => {
    expect(parseTags(',, a ,,, b,')).toEqual(['a', 'b']);
    expect(parseTags('')).toEqual([]);
    expect(parseTags(' , ')).toEqual([]);
  });

  it('removes duplicates, keeping the first occurrence order', () => {
    expect(parseTags('b a B c a')).toEqual(['b', 'a', 'c']);
  });

  it('keeps at most 10 tags', () => {
    const input = Array.from({ length: 15 }, (_, i) => `t${i + 1}`).join(' ');
    expect(parseTags(input)).toEqual(Array.from({ length: 10 }, (_, i) => `t${i + 1}`));
  });

  it('counts duplicates before applying the limit', () => {
    const input = `${Array.from({ length: 10 }, () => 'same').join(' ')} x y`;
    expect(parseTags(input)).toEqual(['same', 'x', 'y']);
  });
});
