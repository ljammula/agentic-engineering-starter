# Step: give the agent the repo's context

**Practice.** Commit an `AGENTS.md` at the repo root that tells a coding agent what a new teammate would ask on day
one: the commands, where things live, the rules the code follows and the traps that break it. Add a glossary for
the domain words. Claude Code reads `CLAUDE.md`; a one-line `CLAUDE.md` holding `@AGENTS.md` imports the same file,
so every agent reads one source.

## Do it

1. Start from the template in agent-configs (`templates/AGENTS.md`).
2. Fill **Commands** with the exact commands for the full check, one test, the contract and running the app. Run
   each one; a command that does not work is worse than none.
3. Fill **Layout** with one line per folder an agent will touch.
4. Fill **Rules** with what the code does that a reader cannot guess from one file: here, that route order decides
   auth, that a new model needs a migration line, the error shape, and that the contract counts response fields.
5. Write `GLOSSARY.md` for the words the issues use.
6. Add `CLAUDE.md` containing `@AGENTS.md`.
7. Check: `git status` shows the three files, and `make verify` still passes.

The files for this app are in `overlay/`; compare yours with them.

## How it was measured

The same twenty tasks ran with and without `overlay/` (`scripts/arm.sh repo-context`), five runs each, with the
same agent and model. Results: `results/repo-context/`.
