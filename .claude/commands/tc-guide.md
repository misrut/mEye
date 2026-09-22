---
description: "[tc 6/6] Generate the project's guides from the plan + built artifacts. The repo-root README is a THIN front door (~15-20 lines) that points into the root map and docs/INDEX.md — not a dump. The operating guide and all other human markdown live under docs/. Only the README stays at root; location-bound files (AGENTS.md/CLAUDE.md/.claude) stay put."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit
---

# /tc-guide — project README (thin) + operating guide (run 6th)

## Placement + retrieval rule
- The **README is a thin front door at the repo root** — it ROUTES, it does not contain the manual.
- **All other human markdown lives under `docs/`** as concern-level leaves (operating guide, status,
  the docs tree, INDEX). Don't dump everything into the README; don't scatter guides into code folders.
- Location-bound files stay untouched: root `AGENTS.md`+`CLAUDE.md`, nested `AGENTS.md`+`CLAUDE.md`
  shims, everything under `.claude/`.

Read `.claude/TC_PLAN.md`, root `AGENTS.md` (map), `docs/INDEX.md`, `.claude/commands/tc.md`,
`.claude/agents/`. Use REAL project items — no placeholders.

## README (repo root) — THIN front door (~15-20 lines)
- One-line what-this-is + the two ground rules (one line each).
- "Where to look" — point to: root `AGENTS.md` (the always-on map), `docs/INDEX.md` (docs map),
  `docs/setup.md` (setup), `docs/OPERATING_GUIDE.md` (daily workflow). Do NOT inline setup or
  architecture here — they are their own doc leaves the reader opens on demand.
- One-line install + one-line "daily work runs through `/tc <task>`".
- **Non-destructive:** if NO `README.md` exists, write it at root. If a human `README.md` already
  exists, do NOT clobber — write `docs/README-tc.md` and tell the user to link it from their README.

## `docs/OPERATING_GUIDE.md` — for the team (a doc leaf; `> Load when: running the workflow.`)
- Two ground rules (one line: the commands follow them for you).
- 1. Setup/refresh — `/token-cruncher` (run 1 proposes `.claude/TC_PLAN.md`; edit folders/agents/tasks;
  run 2 builds). Re-running is safe.
- 2. After it runs — READ `docs/STATUS.md` (PASS → review & merge; FAIL → follow Fix lines; `[!]` →
  optional cleanup).
- 3. Daily work — `/tc <task>`: LIST this project's verbs, one line each; `/tc` alone lists them.
  Note for Cursor/Antigravity teammates: the RULES live in `AGENTS.md` leaves they read natively;
  open the leaf the root map points to for your area.
- 4. Non-negotiables — branch + checkpoints; when unsure re-run and read `docs/STATUS.md`; ask before merging.
- 5. Golden rule — iterative, never one big loop.

Keep both junior-readable: short lines, real names, no internal jargon.

## Safety
Idempotent; propose (don't clobber) human guides (especially an existing root README); never touch
`.cursor/`. Do not commit. Print created/updated. STOP.
