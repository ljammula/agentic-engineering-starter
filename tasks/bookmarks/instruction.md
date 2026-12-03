# Bookmarks

Readers want a private reading list. All four endpoints need a signed-in user (`401` otherwise, like the other protected endpoints).

- `PUT /api/articles/:slug/bookmark` bookmarks the article and answers `204`. Bookmarking an article that is already bookmarked is fine and also answers `204`.
- `DELETE /api/articles/:slug/bookmark` removes the bookmark and answers `204`, also when there was none.
- Both answer `404` for an unknown slug.
- `GET /api/user/bookmarks?limit&offset` returns `{"articles": [...], "articlesCount": n}`. The items have the same shape as in `GET /api/articles`. The most recently bookmarked article comes first (bookmarking an article again after removing it makes it the newest). `limit` defaults to 20 and `offset` to 0 as in the article list, and `articlesCount` is the number of bookmarks before `limit` and `offset` apply.

Bookmarks belong to the user who made them: nobody else sees them, and one user's bookmarks never change another user's list. Articles that have been deleted no longer show up in the list or the count.

The app is in `/app` (Go API in `api/`, React client in `web/`).
