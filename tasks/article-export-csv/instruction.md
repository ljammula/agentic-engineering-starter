# Export my articles as CSV

Authors want a spreadsheet of what they have published.

Add `GET /api/user/articles.csv` (sign-in required, `Authorization: Token <jwt>`):

- `200` with `Content-Type: text/csv; charset=utf-8`.
- The body lists the caller's own articles, newest first, one per line. Other authors' articles are not included.
- The first line is the header `slug,title,createdAt,favoritesCount`.
- Quote fields as RFC 4180 says: a field that contains a comma, a double quote or a line break is wrapped in
  double quotes, and a double quote inside it is written twice.
- `createdAt` is formatted the same way as in the JSON API. `favoritesCount` is the article's current number of favorites.
- Lines end with `\n`. A caller with no articles gets only the header line.
- Without a valid token the answer is `401`, as for the other endpoints under `/api/user`.

The app is in `/app` (Go API in `api/`, React client in `web/`).
