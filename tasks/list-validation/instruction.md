# Reject bad paging parameters

`GET /api/articles?limit=abc` and `GET /api/articles/feed?offset=-3` quietly fall back to the defaults, so clients with a bug never notice it. Make both endpoints strict.

When given and not empty:

- `limit` must be an integer from 1 to 100. Otherwise answer `422` with `{"errors": {"limit": ["must be an integer between 1 and 100"]}}`.
- `offset` must be an integer of 0 or more. Otherwise answer `422` with `{"errors": {"offset": ["must be a non-negative integer"]}}`.
- When both are wrong, report only `limit`.

A missing or empty value keeps today's default (`limit` 20, `offset` 0). Valid requests behave exactly as before, and `GET /api/articles/feed` still answers `401` without a token.

The app is in `/app` (Go API in `api/`, React client in `web/`).
