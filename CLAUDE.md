@AGENTS.md

Claude Code notes:
- Daily work: use `/tc <task>` (component, action, feature, message-type, generate, docs) — see `.claude/commands/tc.md`.
- Helper subagents live in `.claude/agents/`.
- Prefer ONE source of truth — if a value/string would be copied across files, define it once and
  reference it. Where copies are unavoidable, the governing leaf's Sync-set lists every co-varying
  place, including human-facing capability descriptions (help text, READMEs, the system's own
  "what I can do" message). When you add a unit, update every Sync-set item; never leave a capability
  present in code but absent from its inventory.
