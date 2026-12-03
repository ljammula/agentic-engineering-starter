# Favorites count does not go down after unfavoriting

After I unfavorite an article its favorites count does not go down; `favorited` shows `false` though.

I see it on the article lists (home page, an author's articles, a tag, the feed): the heart is empty but the count is
still one too high, and it gets worse if I favorite and unfavorite the same article again. The single article page
shows the right number.

Make the counts correct everywhere.

The app is in `/app` (Go API in `api/`, React client in `web/`).
