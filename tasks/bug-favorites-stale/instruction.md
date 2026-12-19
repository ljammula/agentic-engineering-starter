# Unfavorited, but it still counts

I favorited an article and then unfavorited it. When I open the article afterwards it still shows as one of my
favorites, with my favorite counted.

Expected behaviour: once a user has unfavorited an article, nothing the API reports treats the article as
favorited by that user. That covers the `favorited` flag, `favoritesCount`, and which articles a user's
favorites include. Favoriting it again counts once. Other users' favorites are not affected.

The app is in `/app` (Go API in `api/`, React client in `web/`).
