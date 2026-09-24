# defaultPageLayout — AGENTS.md

Load when: editing the `defaultPageLayout` component (lib/src/features/default/).

## Conventions

- **componentName:** `"defaultPageLayout"` | **typeValue:** `"default"`
- **Param<> fields:** header, body, bodySpacing, footer, buttons, floatingActionButton, canRefresh, layoutConfig, popRoute, bottomBar, bgColor, padding
- Related files in this folder: `MiHeader` (header widget), `ListProcessor` (body/list processing)
- `canRefresh: true` invokes `cubit.invokeAction({action: "refresh"})`; hook your refresh handler in the cubit

## Reference docs

See `documentation/features/page-layouts.md#default-page-layout` for complete JSON key reference and gotchas.
