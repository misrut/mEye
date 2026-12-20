# mEye — map

Load when: always — this is the only always-on file. Open ONLY the leaves a task needs.

## Before you touch anything — route, don't explore
Rules are SCOPED per folder below. Do NOT read or edit source under a critical folder until you've
opened its governing `AGENTS.md`. If the task matches a `/tc <verb>` recipe, follow that recipe and
load its leaf. If it doesn't match anything below, say so and STOP — don't free-explore the repo.
Reading source before its leaf just re-derives rules that are already written down.

## Architecture
mEye is a JSON-driven Flutter widget/action framework: JSON `component`/`action` keys are dispatched
by `MiFactory`/`MiProcessor`/`MiAction` to real widgets and behavior, orchestrated by `MiCubit`. See
`documentation/architecture.md` for the full flow.

## Repo-wide conventions
- New JSON-driven units (components, actions, message types) get an `actionType`/`component`/type key
  registered in the relevant factory/dispatch AND a doc entry — see each leaf's Sync-set.
- One source of truth: don't copy a string/value across files; reference it once.

## Where things live — open the one(s) your task needs
| Topic / area | Load when… | File |
|---|---|---|
| Core framework (cubit, actions, repos, helpers, uiComponents) | editing lib/src/core | lib/src/core/AGENTS.md |
| Chat feature | editing lib/src/features/chat | lib/src/features/chat/AGENTS.md |
| Location/delivery feature | editing lib/src/features/location | lib/src/features/location/AGENTS.md |
| Simple features (auth/gl/notification/popup/theme) | editing one of these small features | lib/src/features/<name>/AGENTS.md |
| Page-layout components (default/list/filter/ordering/purchase_ordering) | editing a page.json layout type | lib/src/features/<name>/AGENTS.md |
| Extension API (MiExtension, registries, MiDataKeys) | plugging domain code (actions, components, layouts, chat message types) into mEye from another package | documentation/core/extension-api.md |
| Misc UI (bottomSheet/drawer/navigation/progressForm/slivers/snackbar) | editing one of these small features | lib/src/features/<name>/AGENTS.md |
| create_app scaffolding tool | editing lib/src/generator or bin/create_app.dart | lib/src/generator/AGENTS.md |
| Docusaurus component site | editing docs/ | docs/AGENTS.md |
| Tests | adding/editing tests | test/AGENTS.md |
| Writing/editing any page.json | need the JSON DSL grammar | documentation/json-authoring-guide.md |
| Docs (architecture, features, testing, generator…) | need prose/background | documentation/INDEX.md |

Derived from: .claude/TC_PLAN.md
