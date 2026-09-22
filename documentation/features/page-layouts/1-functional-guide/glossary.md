# Glossary

## Terms

**card**
Component config template for rendering each item in a list. Scoped to `listKey[index]` or `innerListKey[item_index]`, so `widgetArgs` resolve within that item's data.

**componentName**
String identifier for a layout in the MiFactory registry (e.g., `"defaultPageLayout"`). Used in page.json's `pageLayout` field.

**layoutConfig**
Grid layout string (e.g., `"3-1"`) controlling how children in a column/row flow. Passed to MiColumn/MiRow.

**listKey**
Data path (e.g., `"${items}"`) pointing to a state list. Each element becomes a list item (flat list) or group (nested list).

**innerListKey**
Data path within each group (e.g., `"${items}"`) pointing to the group's sub-items. Only used in nested lists and layouts extending it.

**pageLayout**
The top-level page.json field selecting which container shape to use (e.g., `"nestedListPageLayout"`).

**pageConfig**
Custom config object for layout-specific features (e.g., orderSummaryConfig in OrderingPageLayout).

**searchable**
Boolean enabling search filtering. When true, items/groups with `match: false` in state are hidden.

**Gotcha**
A caveat or unexpected behavior documented inline in the high-level docs.
