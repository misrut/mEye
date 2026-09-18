---
description: "[tc 1/6] Scan THIS repo and PROPOSE an editable plan in .claude/TC_PLAN.md: the layout (lean-single-root for small repos, or map+leaves for larger ones), the critical folders (each a scoped AGENTS.md leaf), an infra/ leaf for root loose-file conventions, the docs leaves, daily /tc tasks, and helper agents. Then write the ALWAYS-ON root as a MAP (routing table with 'Load when' pointers, <=40 lines) + thin root CLAUDE.md + docs/INDEX.md. Discovery-driven; nothing hardcoded."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-map — discover + plan + write the always-on MAP (run 1st)

## The principle (this is what we optimize for)
Minimize tokens by RETRIEVAL, not compression. The ONLY always-on file is a small **map**. Everything
else is a **leaf** the model opens only when its task needs it. Every leaf starts with a `Load when:`
line so the model can decide what to open FROM THE MAP, without opening the leaf to find out.

## Two ground rules
1. TOKENS: always-on = the map only (root `AGENTS.md`, <=40 lines). Detail lives in leaves, loaded on
   demand.
2. SHAREABILITY: the map + leaves are `AGENTS.md` files, read natively by Cursor/Antigravity/Codex.
   Root `CLAUDE.md` is a thin shim (`@AGENTS.md`) so Claude Code loads the map too.

## A. Scan (read-only; git + globs; don't dump trees)
Derive everything from what's actually present. Capture: repo type & size (folder/file counts),
stack(s) + REAL scripts, capabilities present (tests/lint/API/DB/CI/deploy — true/false + evidence),
existing rules files (`.cursor/`, `.github/`, `.windsurf/` are READ-ONLY to us), existing docs
convention (freeze its structure if good), the **loose root files** with substantial conventions
(compose/dockerfile/config/host-scripts/etc.), the few genuinely-distinct domain folders, and the
recurring multi-step jobs.

## B. Choose the layout (write it into the plan)
- **single-lean-root** — for a SMALL or single-concern repo (rough: ~1 behavior-driving area, few
  source files): one lean root `AGENTS.md` (architecture + conventions, <=~80 lines), thin
  `CLAUDE.md`, NO map table, NO leaf split, NO `infra/`. A map isn't worth its overhead here.
- **map+leaves** — otherwise. Always-on root is a map; rules/docs become leaves (below).
Record `Layout: <choice>` + one-line reason in the plan.

## C. Propose the editable plan -> `.claude/TC_PLAN.md`
Pre-fill from discovery; the user adds/removes. Include:
```
# TC_PLAN — token-cruncher setup (edit, then run /token-cruncher again)
Reviewed: no
Layout: map+leaves            # or single-lean-root
Budgets: root-map <=40 lines | each leaf <=150 lines

## Critical folders  (each = a scoped AGENTS.md leaf; keep few — subfolders inherit)
| Folder | Load when… (trigger) | Additive? | Why distinct |
| <path> | editing X here       | yes/no    | <distinct conventions> |
# Additive? = "yes" if NEW units (skills/endpoints/migrations) get added here. Additive leaves MUST
# carry a mandatory Sync-set checklist (every place a new unit must propagate, incl. help/README/
# capability-inventory surfaces). The verifier FAILS an additive leaf with no Sync-set.

## Infra leaf  (rules for loose ROOT files that can't host their own folder)
Create infra/AGENTS.md? <yes if compose/dockerfile/config/scripts have substantial rules | no>
Covers: <list the root files>

## Docs leaves  (concern-level; NOT one giant README)
| Doc | Load when… | Path |
| setup        | first-time setup / install   | docs/setup.md |
| architecture | understanding how it fits     | docs/architecture.md |
| operations   | running/debugging in prod     | docs/operations.md |
| <feature>    | working on <feature>          | docs/<feature>.md |

## Daily tasks for /tc   (only jobs this repo does)
| Verb | What it does | Governing leaf |

## Helper subagents   (add/remove; read-only ones can't write)
| Agent | Keep? | Role |
| explorer/reviewer/coder/verifier=yes; tester=if tests; deployer=if deploy |
```
Show the user the proposed layout + folders + docs leaves + tasks + agents as a short numbered list
and ask them to reply with add/remove (or "confirm"). Apply edits; set `Reviewed: yes`.

## D. Write the always-on root (after the plan is set)
**If `map+leaves`:**
- Root `AGENTS.md` = a MAP, <=40 lines, NO inlined detail:
  - line 1 title; line 2 `Load when: always — this is the only always-on file. Open ONLY the leaves a
    task needs.`
  - `## Before you touch anything — route, don't explore` (~6 lines, IMPERATIVE — this is the
    portable advertising every tool obeys): "Rules are SCOPED. Do NOT read/edit source until you have
    opened the governing `AGENTS.md` for the folder you're touching. If the task matches a `/tc`
    verb, follow that recipe and load its leaf; if you can't, say so and STOP — don't free-explore.
    Reading source before its leaf re-derives rules already written." (Claude Code additionally
    HARD-enforces this via `/tc-enforce` hooks; other tools rely on this block.)
  - `## Architecture` — 3-5 lines, just enough to navigate (not to learn).
  - `## Repo-wide conventions` — only the few that apply on MOST tasks.
  - `## Where things live — open the one(s) your task needs` — a table:
    `| Topic / area | Load when… | File |` with one row per critical-folder leaf, the `infra/` leaf,
    each cross-cutting tripwire as a ONE-LINE pointer (e.g. an invariant → its leaf), and a final row
    `| Docs (setup, architecture, …) | need prose/background | docs/INDEX.md |`.
  - `Derived from: <files>`.
- Root `CLAUDE.md`: `@AGENTS.md` + Claude-only notes (iterative work; `/tc <task>`; `.claude/agents/`).
  Also include the standing **completeness rule**: "Prefer ONE source of truth — if a value/string
  would be copied across files, define it once and reference it. Where copies are unavoidable, the
  governing leaf's Sync-set lists every co-varying place, including human-facing capability
  descriptions (help text, READMEs, the system's own 'what I can do' message). When you add a unit,
  update every Sync-set item; never leave a capability present in code but absent from its inventory."
- `docs/INDEX.md`: a MAP for prose docs — `| Topic | Load when… | File |` skeleton (tc-docs fills it).

**If `single-lean-root`:** root `AGENTS.md` = lean full rules (architecture + conventions, <=~80
lines, no table); root `CLAUDE.md` shim; `docs/INDEX.md` optional. Skip leaves/infra.

## Safety
Read-only against code except the files above + `TC_PLAN.md`. Idempotent (keep a `Reviewed: yes`
plan; don't re-ask); propose (don't clobber) human edits; never touch `.cursor/`. Do not commit. STOP.
