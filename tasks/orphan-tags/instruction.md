# The tag list shows tags that no article has

I removed the tag "draft" from my only article that used it, and later deleted another article. The popular-tags
list on the home page (`GET /api/tags`) still shows both tags, and clicking one finds no articles.

Expected behaviour: `GET /api/tags` lists exactly the tags that at least one existing article currently has,
whether the tag was taken off an article by an edit or went with a deleted article. A tag used by several
articles stays until the last one drops it, and putting a removed tag on an article again brings it back.

The app is in `/app` (Go API in `api/`, React client in `web/`).
