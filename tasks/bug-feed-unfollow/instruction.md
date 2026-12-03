# Unfollowed authors still show up in my feed

I unfollowed an author yesterday, and their articles are still in my feed (`GET /api/articles/feed`), newest first,
mixed with the people I do follow. Their profile does show that I no longer follow them, so only the feed is wrong.
The feed's `articlesCount` includes their articles too.

After an unfollow the feed must hold only articles of the authors I currently follow. Following the author again
brings their articles back.

The app is in `/app` (Go API in `api/`, React client in `web/`).
