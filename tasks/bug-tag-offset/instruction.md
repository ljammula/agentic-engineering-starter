# Paging through a tag shows the same articles on every page

Paging through a tag shows the same articles on every page. On the tag page of the home page, "next page" reloads
the first page's articles again, while paging through all articles, or through one author's articles, works.

Make paging by tag work the same way: `offset` and `limit` must window the articles of the tag, newest first, and
`articlesCount` stays the total number of articles with that tag.

The app is in `/app` (Go API in `api/`, React client in `web/`).
