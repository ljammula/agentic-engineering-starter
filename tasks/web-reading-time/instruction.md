# Show reading time on the article page

Readers want to know how long an article takes to read.

Create `web/src/shared/lib/reading-time.ts` exporting:

- `readingTimeMinutes(markdown: string): number`
- `formatReadingTime(minutes: number): string`, which returns `"1 min read"`, `"5 min read"` and so on.

How `readingTimeMinutes` counts:

1. Remove fenced code blocks: a line that starts with three backticks opens a block, the next such line closes it, and the
   fence lines and everything between them are ignored. A block that is never closed runs to the end of the text.
2. Replace each of these characters with a space: `# * _ ` > [ ] ( ) ! ~ | -` (so `well-known` is two words).
3. A word is a run of non-whitespace characters. Count the words.
4. 200 words per minute, rounded up, never less than 1 (empty text gives 1).

Show the formatted reading time of the article's body on the article page.

The app is in `/app` (Go API in `api/`, React client in `web/`).
