# Bottom Sheet — Overview

## What it does

Displays modal content in a sheet that slides up (compact layout) or in from the side (desktop layout). Wraps children in a scrollable container with drag-to-dismiss and integrates with theme colors.

## Sheet types

Three built-in types via `bottomSheetType`:

- **`defaultBottomSheet`** — Simple wrapper for custom child widgets; ideal for forms or static content.
- **`listBottomSheet`** — Renders a list of items with optional search field and empty state; references items via `listKey`.
- **`selectFromListBottomSheet`** — Multi-select picker with API integration; fetches items, displays with checkboxes, saves selection via `pageSaveApi`.

## Example: Default sheet

```json
{
  "actionType": "showBottomSheet",
  "bottomSheet": {
    "component": "MiBottomSheet",
    "bottomSheetType": "defaultBottomSheet",
    "color": "white",
    "padding": [16, 16, 16, 16],
    "childComponent": {
      "component": "column",
      "children": [
        {
          "component": "text",
          "text": "Choose an option",
          "size": 18,
          "weight": 600
        }
      ]
    }
  }
}
```

## Responsive behavior

- **Compact (< 600dp):** Bottom sheet (full-width, slides up from bottom).
- **Large (≥ 600dp):** Side sheet (40% width, slides in from right).

Responsiveness is automatic via `ResponsiveBuilder.getLayoutType()` and `wolt_modal_sheet`.
