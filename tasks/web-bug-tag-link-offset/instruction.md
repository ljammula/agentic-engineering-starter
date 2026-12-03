# Clicking a tag on page 3 shows an empty list

I was on the third page of the global feed, clicked a tag in the sidebar, and got "No articles are here... yet." Going back
to page 1 by hand and clicking the same tag works. Switching between the Global Feed and Your Feed tabs from a later page
works fine, so it only happens with the tag links.

Clicking a tag should show that tag's first page of articles, keeping the page size.

The app is in `/app` (Go API in `api/`, React client in `web/`).
