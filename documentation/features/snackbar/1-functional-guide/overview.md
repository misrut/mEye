# Snackbar & Toast — Overview

## What it does

Displays brief, floating notifications at the bottom of the screen with auto-dismiss and optional action button. Typically used for confirmations, errors, or lightweight alerts.

## Two modes

### Direct action: `showSnackbar`

Immediate snackbar shown in response to a user action:

```json
{
  "actionType": "showSnackbar",
  "message": "Item deleted",
  "duration": 4000,
  "backgroundColor": "surface",
  "textColor": "onSurface",
  "fontSize": 16,
  "actionButton": {
    "label": "Undo",
    "textColor": "primary",
    "action": {
      "actionType": "restoreItem",
      "itemId": "abc123"
    }
  }
}
```

Clears previous snackbars before showing new one.

### Stream mode: `SnackbarRepository`

App-level error notifications streamed to `SnackbarListener` widget (typically at root):

```dart
SnackbarListener(
  child: YourAppWidget(),
)
```

Listens to `snackbarRepository.snackbarStream` and shows errors non-blocking via callback queue.

### Error action: `throwSnackBarError`

Throw an exception that handlers can catch and convert to snackbar:

```json
{
  "actionType": "throwSnackBarError",
  "message": "Email already exists",
  "errorCode": "AUTH-401",
  "data": {"email": "test@example.com"}
}
```

Throws `SnackbarException` with attached context; caught by app error handlers.

## Styling

Colors are resolved via theme helper:
- `backgroundColor` — theme key or hex (default: white).
- `textColor` — theme key or hex (default: black).
- `fontSize` — px (default: 16).
- Button `textColor` — theme key or hex (default: primary).

Snackbars always render with:
- Floating behavior (fixed at bottom, doesn't push layout).
- Rounded corners (borderRadius: 12).
- Rounded bottom corners with shadow.

## Duration

- `duration` — milliseconds before auto-dismiss (default: 4000).
- User can dismiss by swiping or tapping outside.
- If action button tapped, snackbar closes after action.
