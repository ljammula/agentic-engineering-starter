# Glossary

| Term | Meaning here |
|---|---|
| Conduit | The app: a blogging site (articles, comments, profiles) from the RealWorld project |
| article | A post: `slug`, `title`, `description`, `body`, `tagList`, author, favorites |
| slug | The article's URL id, made from its title; a later article with the same title gets `-2`, `-3`, ... |
| feed | `GET /api/articles/feed`: articles by the authors the current user follows |
| favorite | A user's like on an article; `favoritesCount` counts them |
| follow | A user following another user's profile; drives the feed |
| profile | The public view of a user: `username`, `bio`, `image`, `following` |
| tag | A label on articles; `GET /api/tags` lists those in use |
| contract | `spec/openapi.yml` plus its Hurl suite (`spec/hurl/`): the behaviour every change must keep |
| token | The JWT returned at sign-in; sent as `Authorization: Token <jwt>` |
