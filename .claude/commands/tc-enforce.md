---
description: "[optional] Generate the activation layer so the map+leaves routing fires WITHOUT the operator remembering: (1) HARD enforcement for Claude Code — hooks that block reading/editing source under a critical folder until that folder's AGENTS.md leaf is loaded, plus a prompt-time router that announces the /tc recipe or makes the model explain-and-stop; (2) PORTABLE advertising — an imperative 'route, don't explore' block in the root AGENTS.md map that Cursor/Antigravity/Codex obey. Claude-only parts are clearly labeled."
argument-hint: "[--mode enforce|warn]"
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Task
---

# /tc-enforce — activation: hard enforcement (Claude) + advertising (all tools)

Run after the build. The artifacts (map, leaves, docs) only pay off if the governing leaf is loaded
BEFORE source is read. This phase makes that happen instead of relying on operator discipline.

## Two ground rules
1. TOKENS: enforcement makes leaf-before-source the default, so leaves REPLACE tree-walking instead
   of riding along on top of it.
2. SHAREABILITY: the enforcement hooks are Claude-Code-only (a labeled convenience, like the agents).
   The PORTABLE half — the imperative routing block in `AGENTS.md` — is what carries to Cursor/
   Antigravity/Codex. Never put enforcement logic only a hook can read into the shared layer.

Read `.claude/TC_PLAN.md` (critical folders + the `/tc` verbs + their leaves).

## A. Portable advertising (all tools) — edit the root map
Prepend to root `AGENTS.md` (right after the title) the imperative routing block: "Before you touch
anything — route, don't explore: open the folder's `AGENTS.md` first; if the task matches a `/tc`
verb, follow it or explain-and-stop." Keep it ~6 lines; the map stays lean. This is the only part
other tools get, and a capable model will obey it.

## B. Hard enforcement (Claude Code only) — generate the hook layer
1. Write `.claude/hooks/tc_guard.py` (the generic guard — same script for every repo; stdlib-only).
2. Write `.claude/tc-enforce.json` from the plan:
   - `mode`: `enforce` (block) or `warn` (nudge) — default from `--mode`, else `enforce`.
   - `critical_folders`: every folder that has a leaf (nearest match wins).
   - `verbs`: one row per `/tc` verb — `keywords` that signal the task, the governing `leaf`, optional `guide`.
   - `sync_rules` (for each additive leaf): `{when: <glob of the new-unit file>, also_update: [<globs
     of every co-varying target, incl. capability/help/inventory surfaces>], label}`. Derive these
     from the leaf's Sync-set.
3. Merge the hook registration into `.claude/settings.json` (SessionStart; UserPromptSubmit; PreToolUse
   on Read|Edit|Write|MultiEdit|NotebookEdit; PostToolUse on the same set; **Stop**) —
   non-destructively (keep any existing hooks).
4. Add `.claude/.tc-state/` to `.gitignore` (per-session markers; not committed).

## How it works (state it in the report)
- PreToolUse blocks a source Read/Edit under a critical folder until that folder's `AGENTS.md` (or
  `CLAUDE.md` shim) has been read this session; PostToolUse records the leaf read; SessionStart resets.
  So the FIRST touch of a folder forces its leaf, then source flows freely.
- UserPromptSubmit matches the prompt to a `/tc` verb and injects "load this leaf / follow this
  recipe, or say you can't and stop" — the `/goal`→dispatcher bridge.
- Stop runs the **sync-set check**: if the session added/changed a unit (a `when` glob matched) but
  not all its `also_update` targets were edited, it blocks the turn ONCE with the missing targets
  (block-once per gap, so no loop) — the runtime guarantee that capability/help/inventory surfaces get
  updated, not just enforcement points. (`warn` mode skips the block.)
- Reading the leaf itself, and files outside any critical folder, are never blocked.

## Honest limits (put these in the report)
- Hooks are snapshotted at session start; after install, run `/hooks` or restart so they load.
- Bash `cat`/`grep FILE` bypasses the Read gate (it gates the structured tools). Most source reading
  goes through Read; document this as a known gap rather than fragile bash-parsing.
- Subagents have their own context; the coder/explorer agents are instructed to read the leaf first.
- `python3` must be on PATH (true on macOS + typical dev machines).

## Safety
Idempotent; merge (don't clobber) an existing `settings.json` or root map block; never touch
`.cursor/`. Do not commit. Print created/updated + the chosen mode. STOP.
