# List Page Layouts — AGENTS.md

Load when: editing `listPageLayout` or `nestedListPageLayout` (lib/src/features/list/).

## Conventions

- **ListPageLayout:** Single-level flat list; componentName `"listPageLayout"`, typeValue `"list"`
  - Renders items from `listKey` using `card` template, each item scoped independently
  - No grouping; each item is rendered independently
- **NestedListPageLayout:** Two-level hierarchical list; componentName `"nestedListPageLayout"`, typeValue `"nestedList"`
  - Renders groups from `listKey`, each containing items from `innerListKey`
  - Group headers use `groupTitle` + `groupTitleSize/Weight/Color/Style/Casing`; `groupButtons` rendered beside title
  - Item cards rendered with `card` template scoped to inner items, NOT groups
- **Critical difference:** Do NOT conflate them; List is flat, NestedList is two-level with per-group headers

## Reference docs

See `documentation/features/page-layouts.md#list-page-layout` and `#nested-list-page-layout` for complete JSON keys and gotchas.
