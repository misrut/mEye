# What are page layouts?

Page layouts are the top-level container shapes for pages in meye. Each page.json file specifies a `pageLayout` field—a string name like `"defaultPageLayout"` or `"listPageLayout"`—that selects which container to use. The layout determines how content (header, body, sidebar, list items, filters) arranges on screen and how the page responds to user interaction (refresh, routing, scrolling, modals).

## Where they live

Meye registers six built-in layouts directly in `MiFactory`:

1. **defaultPageLayout** — simple single pane
2. **listPageLayout** — flat list with header and items
3. **nestedListPageLayout** — two-level list (groups → items)
4. **filterPageLayout** — modal two-pane filter picker
5. **orderingPageLayout** — nested list with order summary (tablet/mobile)
6. **purchaseOrderingPageLayout** — nested list with bill summary reading cart state
7. **GL (Generic Layout)** — router feature for dynamic page dispatch

## How layouts connect to JSON

In page.json, the page root specifies:

```json
{
  "pageLayout": "listPageLayout",
  "listKey": "${items}",
  "card": { "component": "MyItemCard" },
  ...
}
```

Meye's page builder resolves `pageLayout` to the matching component factory, passes all JSON keys as config, and renders the layout widget.

## Why separate layouts?

Each layout optimizes for a different use case:
- **default** keeps overhead low (no list machinery)
- **list** / **nestedList** handle variable-length item collections
- **filter** provides modal UX for category-driven filtering
- **ordering** / **purchaseOrdering** add summary panes for order management
- **GL** enables dynamic routing and schema-driven dispatch

See [concepts](concepts.md) for detail on each.
