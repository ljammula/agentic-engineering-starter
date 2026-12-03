# Clean up the tags typed in the editor

The article editor turns the tags text box into the article's `tagList`, and the result is messy: "React, react" creates two
tags, uppercase tags show up next to lowercase ones, and there is no limit on how many tags an article gets.

Create `web/src/shared/lib/tags.ts` exporting `parseTags(input: string): string[]`:

- Split the input on commas and whitespace, in any mix.
- Trim each tag and lowercase it.
- Drop empty entries.
- Drop repeats, keeping the first occurrence and the original order.
- Keep at most 10 tags (after the steps above).

Use it in the editor's create and update actions where they build `tagList` from the form's tags input (an input with no
tags still sends no `tagList`, as today).

The app is in `/app` (Go API in `api/`, React client in `web/`).
