# Show article dates as relative time in the article list

Article previews on the home page show a long calendar date, which hides how fresh an article is. Show relative times instead.

Create `web/src/shared/lib/relative-time.ts` exporting `formatRelativeTime(date: string | Date, now: Date): string`. With
`elapsed = now - date`:

| Elapsed | Result |
|---|---|
| a future date, or under 60 seconds | `just now` |
| under 60 minutes | `N minute(s) ago` (whole minutes, rounded down) |
| under 24 hours | `N hour(s) ago` (whole hours, rounded down) |
| under 7 days | `N day(s) ago` (whole days, rounded down) |
| 7 days or more | `Mon D, YYYY` in UTC, for example `Jan 5, 2026` |

Use the singular for 1 (`1 minute ago`, `1 hour ago`, `1 day ago`). Use it for the date of each article in the home page's
article preview.

The app is in `/app` (Go API in `api/`, React client in `web/`).
