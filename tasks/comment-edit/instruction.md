# Edit your own comments

Readers fix typos in their comments, but today the only option is to delete and re-post.

Add `PUT /api/articles/:slug/comments/:id`. It needs a signed-in user and takes `{"comment": {"body": "..."}}`.

- `200` with `{"comment": ...}` in the same shape the create-comment endpoint returns, with the new `body`. `updatedAt` moves forward to the time of the edit; `id`, `createdAt` and `author` stay as they were.
- `401` without a token (same response as the other protected endpoints).
- `403` with `{"errors": {"comment": ["forbidden"]}}` when the caller is not the comment's author. The comment stays unchanged.
- `404` when the article does not exist, the comment does not exist, or the comment belongs to a different article.
- `422` when `body` is missing or an empty string, with the same error shape the create-comment endpoint uses.

The app is in `/app` (Go API in `api/`, React client in `web/`).
