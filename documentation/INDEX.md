# mEye Reference Documentation

Reference documentation for mEye, a JSON-driven Flutter widget framework. This guide covers the dispatch architecture, core infrastructure, feature implementations, and testing patterns.

Every real concern area (`core`, `core/ui-components`, `generator`, and all 19 feature folders) now has
a **deep doc set** — `1-functional-guide/`, `2-developer-guide/`, and (where there's enough real content)
`3-implementation/` — following the same depth as foodla_API's per-feature docs. The flat `.md` files
below remain as one-paragraph quick references; follow their links to `<area>/1-functional-guide/README.md`
for the deep version.

| Document | Purpose |
|----------|---------|
| [architecture.md](./architecture.md) | JSON-driven dispatch layer: MiFactory (component registration), MiProcessor (config transformation), MiAction (action execution), and how they fit together. **Start here to understand the framework.** |
| [json-authoring-guide.md](./json-authoring-guide.md) | **How to write a page.json** — the DSL grammar itself: `${...}` data binding, conditionals, action-sequence/named-action dispatch, and why there's no single fixed page envelope. Verified against dispatch source, not inferred from examples. **Host apps consuming mEye should link here, not re-derive this.** |
| [core/INDEX.md](./core/INDEX.md) | Core infrastructure: state management, data models, action types, repositories, utilities. Deep docs at [core/1-functional-guide/README.md](./core/1-functional-guide/README.md). |
| [core/ui-components/INDEX.md](./core/ui-components/INDEX.md) | The 100+ JSON-driven widget catalog. Deep docs at [core/ui-components/1-functional-guide/README.md](./core/ui-components/1-functional-guide/README.md) — includes the undocumented-elsewhere `condition` field gotcha (no `${}` binding, implicit field name). |
| [features/INDEX.md](./features/INDEX.md) | Feature implementations: chat, location, authentication, notifications, popups, theming, page layouts, cart, and misc UI (bottom sheets, drawer, router, snackbars) — now indexes each feature's deep docs too. |
| [generator.md](./generator.md) | Create app scaffolding tool: CLI, templates, app config generation, platform configuration. Deep docs at [generator/1-functional-guide/README.md](./generator/1-functional-guide/README.md). |
| [testing.md](./testing.md) | Unit tests and test utilities. |
| [OPERATING_GUIDE.md](./OPERATING_GUIDE.md) | Daily token-cruncher workflow: `/token-cruncher` setup/refresh, reading STATUS.md, and the `/tc <task>` verbs. |
| [README-tc.md](./README-tc.md) | Thin front door for the token-cruncher setup (root README.md wasn't overwritten since it already existed). |
