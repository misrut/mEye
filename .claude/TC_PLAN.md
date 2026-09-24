# TC_PLAN — token-cruncher setup (edit, then run /token-cruncher again)
Reviewed: yes
Layout: map+leaves            # repo is large (lib/src/core alone: 232 files incl. a 135-file UI design
                               # system; chat feature: 63 files across 16 message types) — a single root
                               # file cannot hold real rules for this without blowing the always-on budget.
Budgets: root-map <=40 lines | each AGENTS.md rule leaf <=150 lines (core/generator allowed ~180)
Note: the <=150 leaf budget applies to AGENTS.md rule leaves only. documentation/*.md prose leaves are
the FROZEN pre-existing convention (see below) and are exempt — several were already >150 lines before
this plan existed (documentation/core/actions.md is 440 lines, helpers-and-utils.md is 170) and were
never flagged; length there reflects real content (e.g. a 23-file feature or ~30 actions), not bloat.
Do not fail a documentation/*.md file on line count alone — a verifier should only flag one if its
content looks padded/repetitive, not for being long and complete.

## Existing docs convention — FROZEN, not regenerated
mEye already has a hand-written `documentation/` tree (41 files, INDEX.md hub, terse Load-when-style
leaves) covering core + every feature. This IS the docs-leaf convention for this plan. `docs/` (repo
root) is a SEPARATE, pre-existing Docusaurus site (component reference, currently stale) —
token-cruncher does not touch it and does not use it for its own map/docs output.

**Rev 2 note:** a documentation-accuracy pass found that the original scan (Rev 1) missed 12 of
mEye's 19 `lib/src/features/*` directories entirely — including the 5 that define `page.json`'s actual
top-level shape (`default`, `list`, `filter`, `ordering`, `purchase_ordering`). All 12 are now
documented (`documentation/features/page-layouts.md`, `cart.md`, `misc-ui.md`) and a new
`documentation/json-authoring-guide.md` covers the verified JSON DSL grammar. This revision adds
critical folders + leaves for those 12 so the map actually covers the full repo.

## Critical folders  (each = a scoped AGENTS.md leaf; keep few — subfolders inherit)
| Folder | Load when… (trigger) | Additive? | Why distinct |
| lib/src/core | editing core infra: cubit/state, actions, repositories, helpers, or the uiComponents design system | yes | Framework foundation — the JSON-driven widget/action dispatch layer + 135-file component library; everything else depends on it |
| lib/src/features/auth | editing sign-in/sign-out flow | no | Small, isolated (7 files) |
| lib/src/features/chat | editing the chat feature (cubit, actions, or any of the 16 message-type UI components) | yes | Most complex feature (63 files); message types are a recurring extension point |
| lib/src/features/gl | editing the GL (generic layout/router) feature | no | Small (5 files) |
| lib/src/features/location | editing location tracking or delivery workflow | no | Dual bloc architecture (location_bloc + delivery_bloc), 14 files |
| lib/src/features/notification | editing notifications | no | Small (3 files), includes legacy `OldNotificationRepository` |
| lib/src/features/popup | editing popups | no | Small, single-purpose (4 files) |
| lib/src/features/theme | editing theming | no | Small (4+2 files) |
| lib/src/features/default | editing the `defaultPageLayout` page component | no | Defines one of page.json's top-level shapes; rarely gains new units |
| lib/src/features/list | editing `listPageLayout`/`nestedListPageLayout` | no | Two distinct list-layout components; rarely gains new units |
| lib/src/features/filter | editing `filterPageLayout` | no | Single-purpose filter UI |
| lib/src/features/ordering | editing `orderingPageLayout` | no | Extends nestedList; order-specific pageConfig/completeAction |
| lib/src/features/purchase_ordering | editing `purchaseOrderingPageLayout` | no | Extends nestedList; reads cart state directly |
| lib/src/features/cart | editing cart actions/UI (add/edit/review/save cart, batch/options sheets) | yes | 23 files, 12 actions — a recurring extension point for ordering/purchase-ordering flows |
| lib/src/features/bottomSheet | editing bottom-sheet types | yes | Pluggable sheet-type dispatch (IMiBottomSheetBuilder); new sheet types are a real extension point |
| lib/src/features/drawer | editing the nav drawer/sidebar | no | Small (3 files) |
| lib/src/features/navigation | editing `MiRouter` (the base class host-app routers extend) | no | Single file, but high-impact — every host app subclasses this |
| lib/src/features/progressForm | editing the multi-step progress form component | no | Small (2 files) |
| lib/src/features/slivers | editing the sliver app bar component | no | Small (2 files) |
| lib/src/features/snackbar | editing the snackbar/toast system | no | Small (5 files) |
| lib/src/generator (+ bin/create_app.dart) | editing the `create_app` host-app scaffolding tool | no | Separate concern: code-gen templates that bootstrap a NEW app using mEye, not app runtime code. |
| docs | editing the Docusaurus component reference site | no | Public-facing static site generator project, independent toolchain (yarn/Docusaurus), stale relative to `documentation/` |
| test | adding/editing tests | no | Small suite (3 files) |

## Infra leaf
Create infra/AGENTS.md? no
Reason: root loose files (pubspec.yaml, analysis_options.yaml) are standard Flutter package config with
no unusual custom conventions worth a dedicated leaf; the one genuinely distinct root-adjacent concern
(bin/create_app.dart) is folded into the lib/src/generator leaf above since it's one entry point for
that same subsystem.

## Docs leaves  (concern-level; freezing the existing documentation/ tree, NOT regenerating it)
| Doc | Load when… | Path |
| architecture | understanding the JSON-driven dispatch framework (MiFactory/MiProcessor/MiAction) | documentation/architecture.md |
| json-authoring | writing/editing any page.json (in this repo or a host app) | documentation/json-authoring-guide.md |
| core | working anywhere in lib/src/core | documentation/core/INDEX.md |
| chat | working in the chat feature | documentation/features/chat/overview.md |
| page-layouts | working on default/list/filter/ordering/purchase_ordering | documentation/features/page-layouts.md |
| cart | working on the cart feature | documentation/features/cart.md |
| misc-ui | working on bottomSheet/drawer/navigation/progressForm/slivers/snackbar | documentation/features/misc-ui.md |
| other features | working in auth/gl/location/notification/popup/theme | documentation/features/INDEX.md |
| generator | working on the create_app scaffolding tool | documentation/generator.md |
| testing | running or writing tests | documentation/testing.md |

Docs INDEX: documentation/INDEX.md (already exists, already updated with all rows above).

## Daily tasks for /tc
| Verb | What it does | Governing leaf |
| component | add/modify a JSON-driven UI component in the design system | lib/src/core/AGENTS.md -> documentation/core/ui-components/INDEX.md |
| action | add/modify a core or feature action | lib/src/core/AGENTS.md (generic) or the owning feature's AGENTS.md |
| feature | work within one existing feature module | lib/src/features/<name>/AGENTS.md |
| message-type | add a new chat message type | lib/src/features/chat/AGENTS.md -> documentation/features/chat/message-types/index.md |
| page-layout | add/modify a page-layout type or its cart/misc-ui companions | lib/src/features/<name>/AGENTS.md -> documentation/features/page-layouts.md |
| generate | work on the create_app scaffolding tool | lib/src/generator/AGENTS.md |
| docs | update the documentation/ tree itself | documentation/INDEX.md |

## Helper subagents
| Agent | Keep? | Role |
| explorer | yes | read-only codebase search/lookup |
| reviewer | yes | read-only review against the leaves' conventions |
| coder | yes | implements changes following the governing leaf |
| verifier | yes | read-only; enforces budgets/coverage, writes docs/STATUS.md |
| tester | yes | test/ has a real (if small) suite |
| deployer | no | no deploy scripts/CI pipeline found in this repo |

## Enforcement
Enforcement: claude-hooks   # user has confirmed: turn on hard leaf-before-source gating via /tc-enforce
