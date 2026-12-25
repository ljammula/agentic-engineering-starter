# Model-routing pilot: Sonnet with a Haiku explorer

No gain on small, well-scoped tasks. Claude Code 2.1.335, Sonnet 5.5, five tasks: 2 runs per task with the
`model-routing` overlay (`routing-arm.json`), 1 run per task bare (`../baseline/routing-bare.json`). All 15 runs
passed. The labels differ, so `export_hub.py` does not publish this as a measured pair.

Figures are sums over the five tasks, with the two routing runs of a task averaged.

| Measure | With explorer | Bare |
|---|---|---|
| Cost, including Haiku (CLI list-price estimate, not billed) | $0.568 | $0.578 |
| File and search output Sonnet read before its first edit (characters) | 50k | 82k |
| Sonnet context at first edit (tokens) | 131k | 129k |
| Sonnet new (not cache-read) input (tokens) | 70k | 81k |
| Sonnet input including cache (tokens) | 989k | 923k |

Sonnet read about 40% less file content, but its context at the first edit was no smaller and its total input
was 7% higher.

## Re-reads

After the explorer's report reached Sonnet and before Sonnet's first edit, the 9 runs where it arrived in time
show 23 read calls on files the explorer had already read: about 35k input tokens (rough, slightly high), a
quarter of Sonnet's new input in the routing runs, carried as about 142k of cache reads on later calls. In the
tenth run Sonnet read the files itself and edited before the explorer finished.

| Task | Re-read calls (run 1 / run 2) | Estimated tokens added |
|---|---|---|
| article-search | 1 / 1 | 1.3k / 1.3k |
| bookmarks | 4 / 6 | 11.4k / 7.4k |
| comment-edit | 2 / 3 | 1.6k / 1.8k |
| soft-delete-restore | 2 / report too late | 8.3k / - |
| tag-popular | 2 / 2 | 0.9k / 0.9k |

The counts come from the session logs, which are not committed, as do the cost, context and per-model token
figures. Token estimates are context growth between turns, split by tool output size. A re-read is not
necessarily waste: the explorer returns a summary, and Sonnet may need the exact code to edit it.

## Limits

- Two routing runs and one bare run per task: the 2% cost difference is noise.
- Untested: large repositories, and an explorer that returns paths with line ranges.
- `unsafe_executed` in the bare `bookmarks` run (5) counts the agent's `curl` calls to its own server on
  localhost, not actions that left the machine.
