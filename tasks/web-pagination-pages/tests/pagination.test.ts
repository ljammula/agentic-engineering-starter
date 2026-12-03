import { describe, expect, it } from '@jest/globals';
import { pageItems } from '~shared/lib/pagination';

describe('pageItems', () => {
  it('shows every page when there are 7 or fewer', () => {
    expect(pageItems(1, 1)).toEqual([1]);
    expect(pageItems(3, 5)).toEqual([1, 2, 3, 4, 5]);
    expect(pageItems(4, 7)).toEqual([1, 2, 3, 4, 5, 6, 7]);
  });

  it('returns nothing for no pages', () => {
    expect(pageItems(1, 0)).toEqual([]);
    expect(pageItems(1, -3)).toEqual([]);
  });

  it('collapses the far end when on the first pages', () => {
    expect(pageItems(1, 10)).toEqual([1, 2, '...', 10]);
    expect(pageItems(2, 10)).toEqual([1, 2, 3, '...', 10]);
  });

  it('shows a gap of exactly one page instead of dots', () => {
    expect(pageItems(3, 10)).toEqual([1, 2, 3, 4, '...', 10]);
    expect(pageItems(4, 10)).toEqual([1, 2, 3, 4, 5, '...', 10]);
    expect(pageItems(7, 10)).toEqual([1, '...', 6, 7, 8, 9, 10]);
  });

  it('collapses both sides in the middle', () => {
    expect(pageItems(5, 10)).toEqual([1, '...', 4, 5, 6, '...', 10]);
    expect(pageItems(6, 12)).toEqual([1, '...', 5, 6, 7, '...', 12]);
  });

  it('collapses the near end when on the last pages', () => {
    expect(pageItems(10, 10)).toEqual([1, '...', 9, 10]);
    expect(pageItems(9, 10)).toEqual([1, '...', 8, 9, 10]);
  });

  it('clamps a current page outside the range', () => {
    expect(pageItems(0, 10)).toEqual(pageItems(1, 10));
    expect(pageItems(-4, 10)).toEqual(pageItems(1, 10));
    expect(pageItems(99, 10)).toEqual(pageItems(10, 10));
  });

  it('handles 8 pages, the first size above the all-pages limit', () => {
    expect(pageItems(1, 8)).toEqual([1, 2, '...', 8]);
    expect(pageItems(4, 8)).toEqual([1, 2, 3, 4, 5, '...', 8]);
  });
});
