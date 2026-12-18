# Unfollowed, but the profile still says I follow

I unfollowed an author. Their profile page still says I follow them, and it stays that way after a reload.

Expected behaviour: once a user has unfollowed someone, nothing the API reports about that user treats them as
following the author. Following the author again works, and other users' follows are not affected.

The app is in `/app` (Go API in `api/`, React client in `web/`).
