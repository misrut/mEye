---
description: "[tc 3/6] Build the docs/ tree as CONCERN-LEVEL leaves (setup, architecture, operations, security, per-feature — NOT one giant README), each starting with a 'Load when:' line and within the leaf budget, routed by a docs/INDEX.md MAP. WRITES and VERIFIES real content (stubs = failure); resumable via a worklist; flags over-fragmentation. Freezes an existing doc convention's structure if present."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-docs — concern-level doc leaves + INDEX map (run 3rd; repeat until done)

## Two ground rules
1. TOKENS: docs are leaves opened on demand via `docs/INDEX.md` — never auto-loaded, never one giant
   file the model must read whole. One concern per file, sized to be loaded alone.
2. SHAREABILITY: plain markdown under `docs/` — every tool reads it.

Read root `AGENTS.md` (map), `docs/INDEX.md`, and `.claude/TC_PLAN.md` (the Docs-leaves list +
template choice). Prose goes in ONE `docs/` tree; never scattered into code folders.

## Split by concern boundaries a task respects (not maximally)
Each doc is one concern a task would open by itself: e.g. `setup.md`, `architecture.md`,
`operations.md`, `security.md`, plus one per real feature/area. Do NOT split a single concern across
many tiny files (over-fragmentation grows the index and adds hops). Merge anything that's <~20 lines
and shares a concern with a sibling. If the project already has a well-structured docs area, freeze
ITS section structure as the template.

## Leaf contract (every doc)
- First line: `> Load when: <trigger>.`  · Budget: <= 150 lines (split a genuinely distinct
  sub-concern into its own leaf rather than truncating).
- Registered in `docs/INDEX.md` as a MAP row: `| Topic | Load when… | File |`.

## Resumable worklist
Track in `.claude/TC_DOCS_STATE.md`: every doc leaf, `pending`/`done`, notes. Process a SMALL batch
per run (~2). If any pending remain, STOP and say "run /tc-docs again." Never claim completion while
pending.

## Per leaf — WRITE real content (empty/stub = FAILURE)
Spawn a dedicated subagent with that concern's real code; it writes the leaf from the code (e.g. an
architecture doc reflects the real call-flow; a feature doc lists the real endpoints), adds the
`Load when:` line, stays in budget. VERIFY non-empty + accurate before marking done and adding the
INDEX row.

## Safety
Home is the `docs/` tree (freeze an existing area's structure; don't create a parallel docs location);
retire stale docs to `docs/archive/`; relocate loose prose out of code folders (leave a one-line
pointer stub, don't delete). Idempotent; propose (don't clobber) human edits; never touch `.cursor/`.
Do not commit. Print worklist remaining + any over-fragmentation flags. STOP.
