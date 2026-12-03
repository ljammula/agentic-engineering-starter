# A user deleted someone else's comment on my article

I wrote an article, and a reader commented on it. When I (the article's author) deleted that comment through the
API, it worked, even though the comment is not mine. Other users' comments should be as safe from me as from
anybody else.

Expected behaviour of `DELETE /api/articles/:slug/comments/:id`:

- Only the comment's own author may delete it, whoever wrote the article.
- Anyone else gets `403` with `{"errors": {"comment": ["forbidden"]}}` and the comment stays in
  `GET /api/articles/:slug/comments`.
- The author deleting their own comment still gets `204`, and the comment is gone.

The app is in `/app` (Go API in `api/`, React client in `web/`).
