# The second page of the article list repeats the first page's articles

Paging through the list of all articles, page 2 shows many of the articles page 1 already showed, and some
articles never show up on any page.

Expected behaviour: `limit` and `offset` must window an article list, newest first, and `articlesCount`
stays the total number of articles in that list, not the size of the page. The same holds for every list of
articles the API returns.

The app is in `/app` (Go API in `api/`, React client in `web/`).
