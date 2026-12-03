# Profile statistics

The profile page wants a few numbers without loading every article.

Add `GET /api/profiles/:username/stats`. Signing in is optional and changes nothing in the response. It returns

```json
{"stats": {"articlesCount": 2, "favoritesReceived": 5, "followersCount": 3, "followingCount": 1}}
```

- `articlesCount`: articles the user has written (deleted articles do not count).
- `favoritesReceived`: favorites currently on those articles (an unfavorited article or a deleted article adds nothing).
- `followersCount`: users who follow this user.
- `followingCount`: users this user follows.
- A user who has not written anything, or has no followers, gets zeros.
- An unknown username gives `404` with `{"errors": {"profile": ["not found"]}}`, the same as `GET /api/profiles/:username`.

Existing responses must not change.

The app is in `/app` (Go API in `api/`, React client in `web/`).
