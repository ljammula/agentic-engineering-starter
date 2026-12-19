# Commenting on a deleted article says it worked

I had an article open in a tab while its author deleted it. I posted a comment from that tab and the API answered
201 Created, as if the comment had been saved somewhere.

Expected behaviour: anything addressed to an article by its slug (`/api/articles/:slug` and the paths under it)
answers a slug that belongs to no live article, never written or since deleted, with 404 and
`{"errors": {"article": ["not found"]}}`, and stores nothing. Articles that exist behave as before.

The app is in `/app` (Go API in `api/`, React client in `web/`).
