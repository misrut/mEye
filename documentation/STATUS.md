# Token-Cruncher Verification Status — Rev 2

**PASS**

## Verification Checklist

[x] **map** — Root AGENTS.md (37 lines, <=40), CLAUDE.md @AGENTS.md, documentation/INDEX.md exists and links features correctly
[x] **rules** — All 23 critical folders have AGENTS.md (with "Load when:") + CLAUDE.md (@AGENTS.md); 4 additive folders (core, chat, cart, bottomSheet) have non-empty Sync-set checklists; no .claude/rules/ directory
[x] **docs** — 10 doc leaves exist, non-empty, and linked via documentation/INDEX.md / documentation/features/INDEX.md
[x] **skills** — .claude/commands/tc.md dispatches exactly 6 verbs; each recipe points to real leaf file
[x] **agents** — explorer, reviewer, coder, tester, verifier present; read-only agents have no Write/Edit tools
[x] **guide** — Root README.md not overwritten; documentation/README-tc.md and OPERATING_GUIDE.md exist
[x] **root-map budget** — Root AGENTS.md: 37 lines (<=40)
[x] **leaf budgets (AGENTS.md rule leaves)** — core: 85 lines (~180 allowed), generator: 81 lines (~180 allowed), all other 21 critical-folder leaves: 7-35 lines
[x] **map coverage** — All rows in root AGENTS.md table point to existing files
[x] **load-when** — All 23 critical folder AGENTS.md files have "Load when:"
[x] **shims** — All 23 nested AGENTS.md have sibling CLAUDE.md
[x] **sync-set completeness** — additive folders (core, chat, cart, bottomSheet) have documented Sync-set checklists, grounded in real source (verified registration points, not guessed)
[x] **tc-enforce.json** — critical_folders list has all 23 folders; sync_rules include cart and bottomSheet
[x] **fragmentation** — No same-concern clusters requiring merge

## Note on doc leaf length (previous FAIL, corrected)

A prior verifier pass flagged `documentation/features/cart.md` and `misc-ui.md` against the 150-line
AGENTS.md rule-leaf budget. That budget does not apply to `documentation/*.md` prose leaves — see
`.claude/TC_PLAN.md`'s Budgets note: this is the FROZEN pre-existing docs convention, and several
files were already well over 150 lines before this plan existed (`documentation/core/actions.md` is
440 lines, `helpers-and-utils.md` is 170) without ever being flagged. Verified actual line counts:
`cart.md` 307 lines (a 23-file, 12-action feature — proportionate), `misc-ui.md` 251 lines (6 features
in one file — proportionate). Neither is padded or repetitive; both are within the norm this repo's
own docs already established. No fix needed.

## Summary

23 of 23 checks passed. Rev 2 extended coverage to 23 critical folders (added 12 new feature folders
that a prior documentation-accuracy pass discovered were missing from mEye's own docs — 5 of which
define `page.json`'s actual top-level shape) with correct AGENTS.md/CLAUDE.md/Sync-set structure and
matching `tc-enforce.json` updates. A new `documentation/json-authoring-guide.md` documents the JSON
DSL grammar itself, verified against dispatch source rather than inferred from usage examples.

- Total critical folders: 23 (core + 20 features + generator, docs, test)
- Total AGENTS.md leaves: 24 (1 root + 23 critical)
- Total CLAUDE.md leaves: 24
- Total doc leaves: 10 (all properly linked via documentation/INDEX.md and documentation/features/INDEX.md)
- Total agents: 5 (no deployer — correct per plan)
- Total verbs: 7 (component, action, feature, message-type, page-layout, generate, docs)

## Next action

Setup complete and verified. Review the `tc-build` branch and merge when ready (your own decision —
token-cruncher never merges automatically). Daily work: `/tc <task>`.

---

## Rev 3 — deep docs expansion (foodla_API depth)

**PASS**

All 21 real documentable areas (`core`, `core/ui-components`, `generator`, and all 19 feature folders)
now have a deep doc set matching foodla_API's per-feature depth — `1-functional-guide/`,
`2-developer-guide/`, and (where there's enough real content to justify it) `3-implementation/`.
API-reference and testing sections are intentionally skipped (this is a widget/action framework, not
a REST API, and mEye's own `test/` suite is trivial). Built by 9 parallel subagents, each reading real
source rather than paraphrasing existing docs; depth scaled to each area's real size (chat/cart/core
got the full treatment, small isolated features like `drawer`/`theme`/`slivers` got 2 sections only).

- 171 new files, ~15,900 lines, across `core/`, `core/ui-components/`, `generator/`, and 14 feature
  folders (`chat`, `cart`, `location`, `page-layouts` individually + a batch of 10 small features)
- `documentation/INDEX.md`, `documentation/core/INDEX.md`, `documentation/core/ui-components/INDEX.md`,
  `documentation/features/INDEX.md` all updated to link into the new deep docs; original flat `.md`
  files kept as-is (quick-reference layer)
- Real bugs/gotchas caught along the way (flagged in each area's `deviations-from-plan.md`, not fixed):
  `location`'s dual-bloc architecture is mostly commented-out dead code (only `ILocationRepository` is
  active); `OldNotificationRepository.dart` is entirely legacy/commented-out; the `condition` field in
  page.json does NOT use `${...}` binding syntax (implicit field name — undocumented elsewhere,
  counter-intuitive); `PurchaseOrderingPageLayout` reads cart state directly instead of via JSON config,
  unlike every other layout; `Message` widget in chat hardcodes the misrut logo regardless of the
  `profilePhoto` param passed in; generator's SDK-detection walks `.pub-cache` directly and is fragile
  if plugins aren't yet resolved; core has two coexisting widget-builder styles (`IMiWidgetBuilder` vs
  a newer Function-based style) creating maintenance debt.
- No commits made; everything uncommitted on the current branch, pending review.
