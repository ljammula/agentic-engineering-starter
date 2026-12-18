# An article I titled with only symbols can't be opened, edited or deleted

I posted an article titled "!!!!". It shows up in the article list, but opening it shows me the whole list of
articles instead of the article, and I can't edit or delete it.

Expected behaviour: every article can be fetched, edited and deleted by its slug, whatever its title. An article
whose title has no letters or digits still gets a non-empty slug, and two such articles get different slugs.
The title itself is stored as typed. Articles with ordinary titles keep the slugs they get today.

The app is in `/app` (Go API in `api/`, React client in `web/`).
