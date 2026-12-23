---
description: "[tc 5/6] Generate the Claude-Code helper subagents the plan keeps, into .claude/agents/, each customized to THIS project's leaves and commands. Read-only agents get read-only tools. The verifier it generates enforces the always-on budget and flags over-fragmentation. Claude-Code-only convenience (doesn't port to other tools)."
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-agents — helper subagents (run 5th)

## Two ground rules
1. TOKENS: subagents keep heavy exploration/verbose output out of the main session (own context).
2. SHAREABILITY: subagents are Claude-Code-only; the portable value is `AGENTS.md` + `docs/`, not here.

Read root `AGENTS.md` (map), the leaves, and `.claude/TC_PLAN.md` (Helper-subagents table — create
ONLY those marked keep). Customize each with the project's real vocabulary, leaves, and commands.

## Generate `.claude/agents/<name>.md` — frontmatter (`name`,`description`,`tools`[,`model`]) + body
Each body: read the nearest leaf first; obey the map's routing; strict "Report back as (and ONLY
this): …" output contract so context doesn't leak to the parent.
- **explorer** (Read,Grep,Glob; model haiku) — READ-ONLY path mapper; Answer + key `file:line` + ≤2 notes.
- **reviewer** (Read,Grep,Glob,Bash) — READ-ONLY; reviews `git diff` vs the nearest leaf; Verdict + fixes.
- **coder** (Read,Grep,Glob,Bash,Write,Edit) — ONE scoped task; opens only the leaf(s) the map points
  to for the area it touches; SMALL diffs; no commit/deploy; Done/Files/Follow-ups.
- **tester** — ONLY if tests exist (Read,Grep,Glob,Bash) — runs the real test command; never edits to force pass.
- **deployer** — ONLY if deploy exists (Read,Grep,Glob,Bash) — PLAN-ONLY; ends "AWAITING HUMAN APPROVAL".
- **verifier** (Read,Grep,Glob,Bash) — READ-ONLY build verifier. Re-runs all fail-checks AND the
  budget/fragmentation checks (below), then writes `docs/STATUS.md`.

## The verifier's budget + fragmentation + sync-set checks (bake these in)
- **Always-on budget:** root `AGENTS.md` <= 40 lines (map+leaves layout) or <=~80 (single-lean-root).
  Over budget → `[!]` warn line naming the heaviest section to move into a leaf.
- **Leaf budget:** each `AGENTS.md`/doc leaf <= 150 lines → `[!]` warn if over.
- **Map coverage:** every leaf is reachable from the root map (or `docs/INDEX.md`); every map row
  points to a file that exists → `[ ]` fail if a row is dead or a leaf is unmapped.
- **Over-fragmentation:** flag clusters of tiny same-concern leaves that should merge → `[!]` warn.
- **Load-when:** every leaf begins with a `Load when:` line → `[!]` warn if missing.
- **Shims:** every nested `AGENTS.md` has a sibling `CLAUDE.md` (`@AGENTS.md`) → `[ ]` fail if missing.
- **Sync-set (MANDATORY → FAIL):** every leaf that governs additive work (a folder where new
  units are added, per the plan's `Additive?` column) MUST contain a `## Sync-set` section with a
  non-empty checklist → `[ ]` fail if absent or empty. Best-effort completeness: for a sample unit,
  grep its identifier across the tree; if it appears in a file NOT listed in the sync-set (especially
  a capability/help/README/self-description surface) → `[!]` warn "sync-set may be missing: <file>".
- **Duplicated capability strings:** a distinctive capability sentence hardcoded in 2+ files →
  `[!]` warn "single-source this string instead of syncing copies".
Status lines use `[x]` pass · `[!]` warn (doesn't flip overall to FAIL) · `[ ]` fail.

## Safety
Idempotent; propose (don't clobber) human edits; never touch `.cursor/`. Do not commit. Print
created/updated. STOP.
