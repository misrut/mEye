# filterPageLayout — AGENTS.md

Load when: editing `filterPageLayout` (lib/src/features/filter/).

## Conventions

- **componentName:** `"filterPageLayout"` | **typeValue:** `"filter"`
- **Two-pane modal pattern:** Left pane lists categories (from `listKey`), right pane lists options within selected category (from `innerListKey` within each category)
- **Key fields:** `categoryTitle`, `innerListKey`, `optionTitle`, `optionValueKey` (default: `"id"`)
- **State tracking:** `selectedFiltersKey` stores selected options as `{categoryKey: [value1, value2, ...]}`
- **Actions:** `clearFilterAction` and `applyFilterAction` invoked when user taps buttons
- **Searchable:** When true, shows search field in options pane

## Reference docs

See `documentation/features/page-layouts.md#filter-page-layout` for complete JSON keys and layout behavior.
