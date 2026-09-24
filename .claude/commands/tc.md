---
description: Daily task dispatcher for mEye. /tc <task> — component, action, feature, message-type, page-layout, generate, docs. Never calls /token-cruncher or a tc-* build phase.
allowed-tools: Read, Grep, Glob, Bash, Write, Edit
---

# /tc — daily task dispatcher

mEye is a JSON-driven Flutter widget/action framework: JSON `component`/`action` keys are dispatched by
`MiFactory`/`MiProcessor`/`MiAction` to real widgets and behavior, orchestrated by `MiCubit` (see
`documentation/architecture.md`). New units (components, actions, message types) must be registered in
their dispatch point AND documented — each leaf below has the exact Sync-set.

Read the task from the argument (`$1`/`$ARGUMENTS`). If empty or unrecognized, print this list and STOP:

| Task | What it does |
|---|---|
| `component` | Add/modify a JSON-driven UI component in the design system |
| `action` | Add/modify a core or feature action |
| `feature` | Work within one existing feature module (auth/gl/location/notification/popup/theme) |
| `message-type` | Add a new chat message type |
| `page-layout` | Work on a page-layout type, or its cart/bottomSheet/router companions |
| `generate` | Work on the create_app scaffolding tool |
| `docs` | Update the documentation/ tree itself |

## component
1. Open `lib/src/core/AGENTS.md` first — do not edit `lib/src/core/uiComponents/` before reading it.
2. Open `documentation/core/ui-components/INDEX.md` to find which category doc covers the component
   (or confirm it's new).
3. Follow the leaf's Sync-set: register the component's key in `MiFactory`, then update the matching
   `documentation/core/ui-components/*.md` file (and `docs/docs/Components/` if that Docusaurus
   convention still applies to this component — see `docs/AGENTS.md`).
4. Iterative: smallest sub-task, verify (`flutter analyze` / run the widget), commit, repeat.

## action
1. Open the governing leaf: `lib/src/core/AGENTS.md` for a generic action, or the owning feature's
   `lib/src/features/<name>/AGENTS.md` for a feature-specific one.
2. Open `documentation/core/actions.md` (generic) or the feature's doc in `documentation/features/`
   for existing conventions.
3. Follow the leaf's Sync-set: register the `actionType` in the dispatch point (`MiCubit`'s action
   processors or the feature's own dispatch), then add/update the doc entry.
4. Iterative: smallest sub-task, verify, commit, repeat.

## feature
1. Identify the feature (auth/gl/location/notification/popup/theme) and open
   `lib/src/features/<name>/AGENTS.md` before touching its source.
2. Open the matching section in `documentation/features/simple-features.md` or
   `documentation/features/location.md` for reference.
3. These folders are not additive — no Sync-set to propagate, just follow the leaf's conventions.
4. Iterative: smallest sub-task, verify, commit, repeat.

## message-type
1. Open `lib/src/features/chat/AGENTS.md` first — this folder is additive, the Sync-set is mandatory.
2. Open `documentation/features/chat/message-types/index.md` to see the existing type pattern
   ([Type].dart + [Type]Builder.dart + optional [Type]Card.dart).
3. Follow the leaf's Sync-set exactly: register in `ChatCubit.getAdditionalBuilders()`, add the
   dispatch case to `MessageBuilder`/`ChatMessageCardBuilder` as needed, then add the new
   `documentation/features/chat/message-types/[Type].md` file and its `index.md` row.
4. Iterative: smallest sub-task, verify, commit, repeat.

## page-layout
1. Identify the folder: `lib/src/features/{default,list,filter,ordering,purchase_ordering}` for a
   page-layout type itself, `lib/src/features/cart` for cart actions/UI, `lib/src/features/bottomSheet`
   for sheet types, or `lib/src/features/navigation` for `MiRouter`. Open that folder's `AGENTS.md`
   first.
2. Open `documentation/features/page-layouts.md` (layout shapes), `cart.md`, or `misc-ui.md` as
   relevant — do not assume one layout's top-level JSON keys apply to another.
3. `cart` and `bottomSheet` are additive — follow their Sync-set exactly. The others are not additive.
4. For anything touching `page.json` shape or grammar generally (not one specific layout), read
   `documentation/json-authoring-guide.md` first — it's the authoritative DSL reference.
5. Iterative: smallest sub-task, verify, commit, repeat.

## generate
1. Open `lib/src/generator/AGENTS.md` before touching `lib/src/generator/` or `bin/create_app.dart`.
2. Open `documentation/generator.md` for the CLI/template/config-generation flow.
3. This subsystem is independent of the app runtime — changes here affect newly scaffolded apps, not
   mEye itself.
4. Iterative: smallest sub-task, verify (`dart run meye:create_app` against a scratch dir), commit, repeat.

## docs
1. Open `documentation/INDEX.md` to find the right leaf to edit (don't create a parallel doc — extend
   the existing one).
2. Keep the terse, pointer-style format used throughout `documentation/` (see
   `documentation/core/actions.md` as the style reference): one-sentence purpose, **Location:**, a few
   bullets, gotchas — point at source, don't transcribe it.
3. If a new top-level doc is added, add its row to `documentation/INDEX.md` (or the relevant `core/`
   or `features/` INDEX.md).
4. Iterative: smallest sub-task, verify (links resolve), commit, repeat.
