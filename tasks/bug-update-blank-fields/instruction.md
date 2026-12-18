# Editing an article saved an empty description

I cleared an article's description by mistake and pressed save. The save went through and the article now has an
empty summary. Creating an article would never have allowed that.

Expected behaviour of `PUT /api/articles/:slug`:

- `title`, `description` and `body` are each optional, but any of them that is sent must contain visible text. An
  empty string, or a string of only whitespace, is rejected with 422 and
  `{"errors": {"<field>": ["can't be blank"]}}` (the field's own name, the same message creating an article gives),
  and the article is left unchanged.
- The other rules stay as they are: a title has at least 4 characters, and description and body at most 2048.

The app is in `/app` (Go API in `api/`, React client in `web/`).
