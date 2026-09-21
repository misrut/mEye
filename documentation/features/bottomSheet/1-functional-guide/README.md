# Bottom Sheet — Functional Guide

Modal sheet system for displaying content in responsive, draggable panels. Automatically adapts between bottom sheets on compact layouts and side sheets on larger screens using the `wolt_modal_sheet` package.

## Quick start

In your page JSON, use the `showBottomSheet` action to display a sheet:

```json
{
  "actionType": "showBottomSheet",
  "bottomSheet": {
    "component": "MiBottomSheet",
    "bottomSheetType": "defaultBottomSheet",
    "childComponent": {
      "component": "text",
      "text": "Sheet content here"
    }
  }
}
```

**Key concept:** Bottom sheet types are dispatched via `IMiBottomSheetBuilder` — choose a type (default, list, select), and the framework routes to the right builder.
