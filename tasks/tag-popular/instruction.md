# Popular tags

The tag cloud lists every tag in the database, including tags nobody uses any more. We want the most used ones.

Add `GET /api/tags/popular?limit=N`. It needs no sign-in and returns

```json
{"tags": [{"tag": "golang", "articlesCount": 3}, {"tag": "web", "articlesCount": 2}]}
```

- `articlesCount` is the number of articles (not deleted) that carry the tag.
- Sort by `articlesCount` descending, then by `tag` ascending.
- A tag that no article carries is left out.
- `limit` is optional and defaults to 10. Valid values are the integers 1 to 50; anything else (0, 51, negative, not a number) gives `422` with `{"errors": {"limit": ["must be between 1 and 50"]}}`.
- `GET /api/tags` keeps working as it does today.

The app is in `/app` (Go API in `api/`, React client in `web/`).
