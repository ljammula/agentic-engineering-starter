# Emails are case-insensitive

Two people registered as `Ann@Example.com` and `ann@example.com`, and the second one can never log in the way they typed it. Treat emails as case-insensitive everywhere.

- `POST /api/users` with an email that matches an existing user's email ignoring case is refused with `409` and `{"errors": {"email": ["has already been taken"]}}`, the same response an exact duplicate gets today.
- `POST /api/users/login` succeeds with any casing of the registered email. A wrong password still fails as today.
- `PUT /api/user` changing the email to another user's email, in any casing, is refused with the same `409` response. Changing your own email only in case (for example `ann@x.com` to `Ann@x.com`) is allowed.
- The email is stored and returned exactly as the user typed it when registering or updating; do not lowercase it.

The app is in `/app` (Go API in `api/`, React client in `web/`).
