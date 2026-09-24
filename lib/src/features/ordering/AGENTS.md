# orderingPageLayout — AGENTS.md

Load when: editing `orderingPageLayout` (lib/src/features/ordering/).

## Conventions

- **componentName:** `"orderingPageLayout"` | **typeValue:** `"ordering"`
- **Extends:** NestedListPageLayout; inherits all group/item rendering logic
- **Additions:** `pageConfig` map with nested `orderSummaryConfig.body` (component config for summary pane/sheet) and `completeAction` (button action)
- **Layout:** Tablet/desktop shows side pane with summary; mobile shows bottom sheet; bottom padding auto-adjusts per layout type
- **Critical gotcha:** `pageConfig` drives side-pane or bottom-sheet rendering; if null/missing, no summary is shown

## Reference docs

See `documentation/features/page-layouts.md#ordering-page-layout` for complete keys and NestedListPageLayout inheritance.
