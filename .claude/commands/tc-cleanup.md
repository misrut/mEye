---
description: "Migrate a repo that ALREADY ran an older token-cruncher to the map+leaves (retrieval) layout. Audits the current output, then on the SHARED tc-build branch (no second branch) SHRINKS the always-on root AGENTS.md into a routing map, moves inlined root-file detail into an infra/ leaf, splits any monolithic README/docs into concern-level doc leaves behind docs/INDEX.md, adds missing 'Load when:' headers and nested CLAUDE.md shims, and merges over-fragmented leaves. Non-destructive, idempotent, resumable; ends with the verifier."
argument-hint: "[--audit-only] [--batch N]"
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-cleanup — migrate an existing build to map+leaves (retrieval) layout

Use this on a repo that already has token-cruncher output (root `AGENTS.md`, leaves, `docs/`, `/tc`,
agents) but predates the retrieval design — i.e. an over-stuffed always-on root and/or a monolithic
README. Goal: same information, far less ALWAYS-ON. You do not re-discover the project; you reshape
what's there.

## Principle
Minimize tokens by RETRIEVAL: the only always-on file is a small **map** (root `AGENTS.md`, <=40
lines). Everything else is a **leaf** opened on demand, each starting with `Load when:`. Cleanup moves
content DOWN into leaves and turns root into pointers — it deletes nothing of substance.

## Safety (first)
Confirm a git repo + clean tree (else stop). Use the SAME branch as the build, `tc-build` (checkout if it exists, else create it: `git checkout tc-build 2>/dev/null || git checkout -b tc-build`). Do NOT make a second branch. Commit baseline
FIRST. Idempotent + non-destructive: only reshape files token-cruncher created; if a file was
hand-edited beyond recognition, PROPOSE the change under `.claude/tc-proposals/` instead
of rewriting it. NEVER touch `.cursor/`, `.windsurf/`, `.github/`, or anything the tool didn't create.
Commit a checkpoint after each step.

## A. Audit -> write `.claude/TC_CLEANUP_AUDIT.md` (and STOP here if `--audit-only`)
Report, with line counts and paths:
1. **Always-on weight:** root `AGENTS.md` line count vs the 40-line map budget; list its heaviest
   sections and where each should go (which leaf).
2. **Inlined root-file detail:** sections in root `AGENTS.md` describing loose ROOT files
   (compose/dockerfile/config/scripts) — these belong in `infra/AGENTS.md`.
3. **Cross-cutting invariants** inlined in root that already have (or need) a home leaf — keep a
   one-line pointer in root, move the full rule to the leaf.
4. **Monolithic docs:** a README or any `docs/*.md` over the 150-line leaf budget, or a README that
   inlines setup/architecture/etc. — list the concerns to split into separate doc leaves.
5. **Missing `Load when:` headers** on leaves; **missing nested `CLAUDE.md` shims** beside nested
   `AGENTS.md`.
6. **Over-fragmentation:** clusters of tiny same-concern leaves/docs that should merge.
7. **Map gaps:** leaves not reachable from root map / `docs/INDEX.md`; map rows pointing to missing files.
8. **Sync-set gaps (mandatory fix):** for every leaf that governs additive work, check it has a
   `## Sync-set` checklist. For a sample unit, grep its identifier/capability strings across the tree;
   list every file that co-varies but is NOT in the sync-set — especially description surfaces (help
   text, READMEs, the system's "what I can do" message, OpenAPI/`--help`). Also list any distinctive
   capability string hardcoded in 2+ files (candidates to single-source rather than sync).
Build a worklist `.claude/TC_CLEANUP_WORKLIST.md` (`- [ ] <step>`), then proceed.

## B. Migrate — a BOUNDED batch per run (default 4 worklist items; `--batch N`)
Do the smallest safe edits, one at a time, committing between:
1. **Create `infra/AGENTS.md`** (+ `CLAUDE.md` shim) and MOVE the inlined root-file conventions there
   verbatim; add its `Load when:` line. Replace each moved section in root with nothing (the map row
   covers it).
2. **Shrink root `AGENTS.md` to a map** (<=40 lines): keep architecture (<=5 lines) + the few global
   conventions + a `| Topic | Load when… | File |` table with one row per leaf (existing + new infra +
   a `docs/INDEX.md` row) + the `Derived from:` line. Everything else has moved to a leaf.
3. **Add `Load when:` headers** to every leaf that lacks one (derive the trigger from the leaf's scope).
4. **Add missing nested `CLAUDE.md` shims** (`@AGENTS.md`) beside each nested `AGENTS.md`.
5. **Split monolithic docs:** carve the README / oversized docs into concern-level leaves
   (`docs/setup.md`, `docs/architecture.md`, …), each with a `Load when:` line and within budget;
   build/refresh `docs/INDEX.md` as the map; reduce the README to a THIN front door that routes to the
   root map + `docs/INDEX.md` (non-destructive if the README is human-owned → write `docs/README-tc.md`).
6. **Merge over-fragmented leaves** into their shared concern; update the map rows.
7. **Add the mandatory Sync-set** to every additive leaf that lacks one: a
   `## Sync-set — when you add/change a <unit>, update ALL of these` checklist covering every
   co-varying place (enforcement AND description surfaces). Where the same string is copied across
   files, COLLAPSE it to one source and reference it instead of listing copies; only keep a sync entry
   for things that can't be unified.
Mark each worklist item `[x]`. If items remain, STOP and say "run /tc-cleanup again to continue."

## C. Verify
Dispatch the `verifier` subagent (or run its checks): root map <=40 lines; every leaf <=150 and starts
with `Load when:`; every leaf has a `CLAUDE.md` shim; every leaf is reachable from the map and every
map row resolves; no over-fragmentation; no detailed root-file rules left in root. Write `docs/STATUS.md`
(`[x]`/`[!]`/`[ ]`), then STOP.

## Finish
Do NOT merge `tc-build` (human decision). Print `docs/STATUS.md` + the before/after root line count,
and STOP. (Can also be pasted as a one-off prompt if the slash command isn't installed.)
