# Throttle repeated failed logins

Someone can currently guess a password as fast as they can send requests to `POST /api/users/login`. Add a limit.

- After 5 failed login attempts for the same email within 15 minutes, further attempts for that email return
  `429` with `{"errors": {"login": ["too many failed attempts, try again later"]}}`. This holds even when the
  password is right, until 15 minutes after the 5th failure.
- Emails are compared case-insensitively: `Ann@Test.com` and `ann@test.com` share one count.
- A failed attempt is one that answers `401` (unknown email or wrong password). Requests rejected with `422` do not count.
- A successful login before the limit is reached resets the count for that email.
- Other emails are not affected.

The app is in `/app` (Go API in `api/`, React client in `web/`).
