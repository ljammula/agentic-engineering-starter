# Search articles by text

Readers want to find articles by a word in the title or description.

Add an optional `q` query parameter to `GET /api/articles`:

- An article matches when `q` appears in its `title` or `description`, ignoring case.
- `q` combines with the existing filters (`tag`, `author`, `favorited`) and with `limit` and `offset`.
- `articlesCount` is the number of matching articles before `limit` and `offset` apply.
- An empty or missing `q` changes nothing.
- No match returns `200` with `{"articles": [], "articlesCount": 0}`.

The app is in `/app` (Go API in `api/`, React client in `web/`).
