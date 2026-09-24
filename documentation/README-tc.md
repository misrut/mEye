# mEye — token-cruncher front door

mEye already has a root `README.md` (package overview/usage) — this file is the thin front door for
the token-cruncher retrieval setup instead, since the real README wasn't overwritten.

**Two ground rules:** (1) tokens are minimized by retrieval, not compression — only `AGENTS.md` at the
root is always-on, everything else is a leaf opened on demand. (2) rules are scoped — don't read/edit
source under a critical folder until you've opened its `AGENTS.md`.

**Where to look:**
- [`AGENTS.md`](../AGENTS.md) — the always-on map (routing table to every leaf)
- [`documentation/INDEX.md`](./INDEX.md) — the docs map (architecture, core, features, generator, testing)
- [`documentation/OPERATING_GUIDE.md`](./OPERATING_GUIDE.md) — daily workflow, `/tc <task>` verbs
- [`documentation/STATUS.md`](./STATUS.md) — result of the last `/token-cruncher` build (once run)

**Daily work** runs through `/tc <task>` — see the operating guide for the full verb list.

Consider linking this file from the root `README.md` (e.g. a line under a "Contributing" or
"For agents" section) so it's discoverable from the usual entry point — not done automatically since
the real README is yours to edit.
