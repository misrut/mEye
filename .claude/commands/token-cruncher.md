---
description: The ONE command the team runs. RUN 1 scans the repo and proposes an editable plan (.claude/TC_PLAN.md) — layout, critical folders, infra leaf, docs leaves, agents, daily tasks — then stops for you to add/remove. RUN 2 builds from the plan (map -> rules -> docs loop -> skills -> agents -> guide), each phase in its own subagent on a tc-build branch with checkpoint commits, a fail-check after each, and a final VERIFIER that enforces the always-on token budget and writes docs/STATUS.md. Daily work uses /tc <task>.
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /token-cruncher — define the plan, then build everything + verify

We minimize tokens by RETRIEVAL, not compression: the only always-on file is a small **map** (root
`AGENTS.md`, <=40 lines); all detail lives in **leaves** the model opens on demand, each tagged with a
`Load when:` trigger. Output stays shareable (AGENTS.md leaves read natively by Cursor/Antigravity/
Codex; a thin root `CLAUDE.md` imports the map for Claude Code). Nothing is hardcoded — everything is
driven by `.claude/TC_PLAN.md`.

## Why two runs
Which folders are "critical", which become leaves, which agents/tasks exist — these are human
decisions. RUN 1 proposes them; you edit; RUN 2 builds. (A subagent can't stop to ask you mid-run, so
plan-then-build is how "define / add / remove your folders" works cleanly.)

## Safety (every run)
Confirm a git repo (else say `git init`). Require a clean tree (else stop). Create/checkout `tc-build`;
commit the baseline FIRST. No commits = the one cause of unrecoverable loss — checkpoint after each phase.

## RUN 1 — propose the plan (if `.claude/TC_PLAN.md` missing OR `Reviewed: no`)
Run **map** in THIS context (foreground — it talks to you): carry out `.claude/commands/tc-map.md`. It
scans, picks the layout (single-lean-root for small repos, else map+leaves), and writes a PROPOSED
`.claude/TC_PLAN.md`, then asks you to add/remove. Then STOP:
> "Plan proposed in `.claude/TC_PLAN.md`. Add/remove critical folders, the infra leaf, docs leaves,
> agents, and daily tasks (or reply with changes), then run `/token-cruncher` again to build."
Do NOT continue on run 1.

## RUN 2 — build from the confirmed plan
Run these IN ORDER, EACH IN ITS OWN SUBAGENT (fresh context — the safe equivalent of `/clear`):
1. **map**    — finalize the always-on root from the plan if not already written.
2. **rules**  — `.claude/commands/tc-rules.md` (a leaf + `CLAUDE.md` shim per critical folder, plus
                `infra/AGENTS.md` if the plan asks; each leaf has a `Load when:` line). Skipped if
                `Layout: single-lean-root`.
3. **docs**   — LOOP: a FRESH subagent runs `.claude/commands/tc-docs.md` (small batch); repeat until
                no doc leaves are pending.
4. **skills** — `.claude/commands/tc-skills.md` (the `/tc` dispatcher from the plan's tasks).
5. **agents** — `.claude/commands/tc-agents.md` (only the agents the plan keeps).
6. **guide**  — `.claude/commands/tc-guide.md` (thin root README + `docs/OPERATING_GUIDE.md`).
7. **enforce** (optional) — `.claude/commands/tc-enforce.md`: if the plan opts in
   (`Enforcement: claude-hooks`), generate the activation layer — hard leaf-before-source enforcement
   for Claude Code (hooks) + the portable "route, don't explore" block in the root map for other tools.
After EACH phase: `git add -A && git commit -m "tc: <phase>"`, then run its FAIL CHECK. On FAILURE:
STOP, write the short note to `docs/STATUS.md`, give the one corrective action — do NOT continue.

## Why not `/clear` between phases
`/clear` wipes the whole window and would erase this wrapper mid-run. Fresh context per phase comes
from subagents instead.

## Fail checks (after each phase; short, plain)
- map:    root `AGENTS.md` exists; for map+leaves it is a routing table <=40 lines (architecture +
          conventions + a "Where things live / Load when…" table) with NO inlined per-area detail;
          root `CLAUDE.md` first line is `@AGENTS.md`; `docs/INDEX.md` exists.
- rules:  each critical folder + the infra leaf has an `AGENTS.md` (starting with `Load when:`) AND a
          sibling `CLAUDE.md` (`@AGENTS.md`); every leaf the plan marks `Additive? yes` contains a
          mandatory `## Sync-set` checklist (FAIL if absent); no detailed root-file rules left in root
          `AGENTS.md`; no `.claude/rules/`. (No-op under single-lean-root.)
- docs:   no doc leaves pending; each is real, non-empty, starts with `Load when:`, and is in `docs/INDEX.md`.
- skills: `.claude/commands/tc.md` dispatches exactly the plan's verbs; recipes point to leaves.
- agents: `.claude/agents/` has exactly the kept agents (read-only ones have no write/exec tools).
- guide:  root README is a THIN front door (routes to the map + `docs/INDEX.md`, not a dump), or
          `docs/README-tc.md` if a README already existed; `docs/OPERATING_GUIDE.md` exists.
Each FAIL note: "<phase>: <what's wrong>. Fix: <one short action>." Default fix: "re-run /token-cruncher".

## Final phase — VERIFIER
Dispatch the `verifier` subagent (READ-ONLY). It re-runs all fail checks PLUS the budget/coverage/
fragmentation/load-when/shim checks, and writes `docs/STATUS.md`: a `PASS | FAIL` header, one line per
check (`[x]` pass · `[!]` warn · `[ ]` fail), a Fix list, and the next action. `[!]` warnings (a leaf
over budget, an over-stuffed root, over-fragmented docs) are listed but do not flip the header to FAIL
— they point at `/tc-cleanup`.

## Finish
Do NOT merge `tc-build` (human decision). Print `docs/STATUS.md` and STOP.
