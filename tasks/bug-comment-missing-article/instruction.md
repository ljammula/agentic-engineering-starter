# Commenting on a deleted article says it worked

I had an article open in a tab while its author deleted it. I posted a comment from that tab and the API answered
201 Created, as if the comment had been saved somewhere.

Expected behaviour of the comment endpoints under `/api/articles/:slug/comments`:

- When no article has that slug, or the article has been deleted, every comment endpoint (posting a comment,
  listing comments, deleting a comment) answers 404 with `{"errors": {"article": ["not found"]}}`, and nothing is
  stored.
- For an article that exists, comments work as before.

The app is in `/app` (Go API in `api/`, React client in `web/`).
