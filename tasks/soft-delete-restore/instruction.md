# Let authors restore a deleted article

Authors sometimes delete an article by mistake and have no way to get it back. `DELETE /api/articles/:slug`
must keep working exactly as it does today for every client. Add a way to undo it.

`POST /api/articles/:slug/restore` (sign-in required):

- The author of a deleted article gets `200` with the article in the same shape as `GET /api/articles/:slug`.
- The restored article is back everywhere it was before the deletion: single-article reads, the article list,
  its tag filter, the author's feed for followers, and the lists of its favorites. Its slug, comments, tags and
  favorites are the same as before it was deleted.
- Someone who is not the author gets `403` with `{"errors": {"article": ["forbidden"]}}`.
- `404` with `{"errors": {"article": ["not found"]}}` when the slug is unknown, or when the article is not deleted.
- `401` without a valid token.

The app is in `/app` (Go API in `api/`, React client in `web/`).
