# Collapse long page lists in the home page pagination

With many articles the home page lists every page number. Show a compact list instead.

Create `web/src/shared/lib/pagination.ts` exporting `pageItems(current: number, total: number): (number | '...')[]` for
1-based pages:

- `total <= 0` gives `[]`.
- `total <= 7` gives every page, `1..total`.
- Otherwise show the first page, the last page, the current page and one neighbour on each side, in order.
- A gap of two or more pages between shown pages becomes one `'...'`; a gap of exactly one page shows that page instead.
- `current` outside `1..total` is clamped into it first.

For example `pageItems(5, 10)` is `[1, '...', 4, 5, 6, '...', 10]` and `pageItems(3, 10)` is
`[1, 2, 3, 4, '...', 10]`. Use it for the pagination under the home page article list (the current page comes from the
`offset` and `limit` in the URL; each number still links to its page, and `'...'` is not a link).

The app is in `/app` (Go API in `api/`, React client in `web/`).
