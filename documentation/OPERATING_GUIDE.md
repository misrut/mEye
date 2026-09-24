# Operating Guide

> Load when: running the token-cruncher workflow (setup/refresh or daily work).

Two ground rules the commands below follow for you: tokens are minimized by retrieval (only
`AGENTS.md` is always-on), and rules are scoped (open a folder's leaf before editing its source).

## 1. Setup / refresh
Run `/token-cruncher`. RUN 1 proposes/updates `.claude/TC_PLAN.md` (critical folders, docs leaves,
`/tc` verbs, agents) and stops for review. Edit the plan, then run `/token-cruncher` again — RUN 2
builds: map → rules → docs → skills → agents → guide → enforce. Re-running is safe (idempotent).

## 2. After it runs
Read `documentation/STATUS.md`. `PASS` → review the `tc-build` branch and merge when ready. `FAIL` →
follow the Fix line for the failing check, then re-run. `[!]` warnings (over-budget leaf, fragmentation)
don't block — they point at `/tc-cleanup` if you want to address them.

## 3. Daily work
Use `/tc <task>` — this project's verbs:
- `component` — add/modify a JSON-driven UI component
- `action` — add/modify a core or feature action
- `feature` — work within one existing feature module
- `message-type` — add a new chat message type
- `generate` — work on the create_app scaffolding tool
- `docs` — update the documentation/ tree itself

`/tc` alone (no task) lists these. Each recipe points to the one `AGENTS.md` leaf and one doc file for
that task — it doesn't copy the rules inline.

For Cursor/Antigravity/Codex teammates: the rules live in `AGENTS.md` leaves you read natively — open
the leaf the root `AGENTS.md` map points to for the area you're touching, same as above.

## 4. Non-negotiables
- Work happens on a branch with checkpoint commits per phase — never one big uncommitted run.
- If unsure whether the setup is current, re-run `/token-cruncher` and read `documentation/STATUS.md`.
- Ask before merging `tc-build` into your main branch — that's a human decision.

## 5. Golden rule
Iterative: smallest sub-task, verify, commit, repeat. Never one big loop.
