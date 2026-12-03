import { describe, expect, it } from '@jest/globals';
import {
  getGlobalFeedLink,
  getPersonalFeedLink,
  getTagFeedLink,
  parseHomeSearchParams,
  toHomeSearch,
} from '~pages/home/home.state';

const onPageThree = { limit: 10, offset: 20 };

function parsed(search: string) {
  return Object.fromEntries(new URLSearchParams(search));
}

describe('home links', () => {
  it('a tag link starts at the first page and keeps the page size', () => {
    expect(parsed(getTagFeedLink({ ...onPageThree, feed: 'personal' }, 'react'))).toEqual({
      limit: '10',
      offset: '0',
      tag: 'react',
    });
    expect(parsed(getTagFeedLink({ limit: 20, offset: 40, tag: 'old' }, 'new'))).toEqual({
      limit: '20',
      offset: '0',
      tag: 'new',
    });
  });

  it('the global and personal feed links start at the first page', () => {
    expect(parsed(getGlobalFeedLink({ ...onPageThree, tag: 'react' }))).toEqual({ limit: '10', offset: '0' });
    expect(parsed(getPersonalFeedLink({ ...onPageThree, tag: 'react' }))).toEqual({
      limit: '10',
      offset: '0',
      feed: 'personal',
    });
  });
});

describe('home search params', () => {
  it('round-trips through the query string', () => {
    const params = { limit: 5, offset: 15, tag: 'go' };
    expect(parseHomeSearchParams(new URLSearchParams(toHomeSearch(params)))).toEqual(params);
  });

  it('falls back to defaults for bad values', () => {
    expect(parseHomeSearchParams(new URLSearchParams('limit=abc&offset=-3'))).toEqual({ limit: 10, offset: 0 });
  });
});
