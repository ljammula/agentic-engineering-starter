# The article still looks favorited after I unfavorite it

I favorited an article, then changed my mind and unfavorited it. The article page still shows it as one of my
favorites.

Expected behaviour after a user favorites and then unfavorites an article:

- The unfavorite response, `GET /api/articles/:slug` and the article lists all show `favorited: false` for that user.
- `favoritesCount` everywhere counts only the users who favorite the article now.
- Favoriting it again counts once.

The app is in `/app` (Go API in `api/`, React client in `web/`).
