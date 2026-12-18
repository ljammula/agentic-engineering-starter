# Someone else retitled my article

A teammate showed me that, logged in as themselves, they could change the title of one of my articles. I had
assumed only I could touch my own posts.

Expected behaviour:

- Only an article's author may change it in any way, editing it or removing it. When any other signed-in user
  tries, the API answers 403 with `{"errors": {"article": ["forbidden"]}}` and the article stays exactly as it was.
- The author can still edit and delete their own articles.
- Other users can still read, favorite and comment on the article.

The app is in `/app` (Go API in `api/`, React client in `web/`).
