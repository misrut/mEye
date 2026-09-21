---
description: "[tc 4/6] Generate the daily command /tc as a dispatcher in .claude/commands/tc.md, one recipe per task verb in .claude/TC_PLAN.md. Each recipe is SHORT and points to its governing leaf (AGENTS.md) + the one doc leaf to open — it never copies rule text. Namespaced; separate from the build so daily work can't trigger a rebuild."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-skills — build the daily command /tc (run 4th)

## Two ground rules
1. TOKENS: a recipe loads only itself + the ONE leaf it names — no re-exploring, no always-on detail.
2. SHAREABILITY: the substance lives in `AGENTS.md` leaves (read by other tools); `/tc` just points.

Read root `AGENTS.md` (map), the leaves, and `.claude/TC_PLAN.md` (the task list). Build recipes ONLY
for the plan's verbs.

## Generate ONE command: `.claude/commands/tc.md`
`/tc <task>` is the single namespaced daily command (no generic `/api` `/docs` names that clash with
built-ins or the `tc-*` build phases). It must NEVER call `/token-cruncher` or a `tc-*` phase.
It reads the task from `$1` / `$ARGUMENTS` and runs the matching recipe. Each recipe:
- lists the ordered steps + the REAL project commands (from discovery),
- POINTS to its governing leaf (`<folder>/AGENTS.md`) and the ONE `docs/` leaf to open (per the map /
  INDEX) — never copies rules,
- ends with "iterative: smallest sub-task, verify, commit, repeat",
- and on empty/unknown `$1` prints the task list and STOPS.
Open with a 1-paragraph architecture reminder (from the root map) so a recipe has context without
re-reading the tree.

## Safety
Idempotent; propose (don't clobber) a human-edited `tc.md`; never touch `.cursor/`. Do not commit.
Print created/updated. STOP.
