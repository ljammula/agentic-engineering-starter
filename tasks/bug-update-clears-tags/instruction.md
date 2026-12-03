# Renaming an article drops its tags

I fixed a typo in the title of one of my articles and all its tags disappeared. The same edit with only the body
changed keeps them, so it seems to depend on what is in the request.

Expected behaviour of `PUT /api/articles/:slug`:

- When `tagList` is absent from the body, the article's tags are kept, whatever other fields change (title,
  description, body), including when a new title changes the slug.
- When `tagList` is present, it replaces the tags; `"tagList": []` clears them.

The app is in `/app` (Go API in `api/`, React client in `web/`).
