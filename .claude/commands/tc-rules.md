---
description: "[tc 2/6] Write the RULES leaves: a scoped AGENTS.md (+ CLAUDE.md shim) in each critical folder from the plan, plus an infra/AGENTS.md leaf owning the loose ROOT-file conventions (compose/dockerfile/config/scripts) so they load on demand instead of riding in the always-on root. Each leaf starts with a 'Load when:' line and stays within the leaf budget. Derived from real code; shareable; never .claude/rules."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-rules — scoped AGENTS.md leaves (run 2nd)

## Two ground rules
1. TOKENS: a leaf loads only when a task touches its area — it is NOT in the always-on root.
2. SHAREABILITY: `AGENTS.md` is read natively by Cursor/Antigravity/Codex. NEVER `.claude/rules/`.
   NEVER shorten a leaf to save tokens — scoping is the saving; the detail IS the value.

Read root `AGENTS.md` (the map; if missing, run /tc-map) and `.claude/TC_PLAN.md`. If
`Layout: single-lean-root`, there are no leaves to write — STOP and say so. Otherwise build only the
leaves the plan lists.

## Leaf contract (every leaf)
- **First line:** `> Load when: <discriminating triggers>.` (e.g. "editing/adding a skill",
  "changing the mount order", "single-token replies / ctx changes"). This is what lets the model
  decide from the map without opening the file.
- **Budget:** aim <= 150 lines. If a leaf would blow the budget, split by sub-concern (a deeper leaf)
  rather than truncating — but don't over-split (see tc-map's over-fragmentation note).
- **Delta only:** the root map carries architecture + global conventions; a leaf holds only what
  DIFFERS for its area. Don't repeat the root.
- **Claude Code shim:** beside each `AGENTS.md` write a `CLAUDE.md` whose body is exactly `@AGENTS.md`
  (Claude Code reads nested `CLAUDE.md`, not nested `AGENTS.md`; other tools read the `AGENTS.md`).
- **Sync-set (MANDATORY for any leaf that governs additive work** — a folder where new units like
  skills/endpoints/migrations get added). The leaf MUST contain a section:
  `## Sync-set — when you add or change a <unit>, update ALL of these (keep in lockstep)` followed by
  a checklist. Build it by TRACING CO-VARIATION in the real code: grep for the unit's identifiers /
  capability strings across the whole tree and list EVERY place that changes when a unit is added —
  not just the decision/enforcement points (allowlists, routers, configs) but every place the
  capability is **described**: help text, READMEs, OpenAPI/`--help`, and the system's own
  self-description / capability inventory (e.g. a "here's what I can do" message). A leaf that lists
  only enforcement points and omits description surfaces is INCOMPLETE and will fail verification.
  - **Prefer one source over a sync rule.** If the same string is hardcoded in 2+ files, COLLAPSE it
    to a single definition the others reference, and don't list the copies. Only keep a sync entry for
    things that genuinely can't be unified (e.g. a gate allowlist vs. a human sentence in another file).

## What to write
1. **One leaf per critical folder** in the plan: derive its distinct conventions by READING its real
   code (cite sources): patterns, sequences, do/don'ts, naming, gotchas, a short example.
2. **`infra/AGENTS.md`** (if the plan asks for it) — owns the conventions for loose ROOT files that
   can't host their own folder (docker-compose, dockerfile, config.json, host scripts, etc.). It
   describes files at the repo root (e.g. `../docker-compose.yaml`); that's expected. This is the leaf
   that keeps the always-on root small — those detailed rules belong here, not in root `AGENTS.md`.
3. **Cross-cutting invariants** (e.g. a ctx/config invariant spanning folders): the FULL rule lives in
   the most relevant leaf; the root map carries only a ONE-LINE pointer to it. Never inline the full
   invariant into root.
- Restore-first: if earlier detailed rules survive in editor local history / a Claude Code checkpoint,
  restore them verbatim, then top up by derivation.
- Conditional: testing rules only if tests exist, migration rules only if migrations exist, etc.

## Safety
Scoped; no duplication; never `.claude/rules/`. Idempotent; propose (don't clobber) human edits
(track created files); never touch `.cursor/`. Do not commit. In the report list every
`AGENTS.md`+`CLAUDE.md` pair, each leaf's line count vs budget, and label rules restored vs derived. STOP.
