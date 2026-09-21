# Snackbar & Toast — Developer Guide

Stream-based notification system with two pathways: direct `ShowSnackbarAction` for imperative snackbars, and `SnackbarRepository` + `SnackbarListener` for declarative error streaming.

## Architecture at a glance

```
Pathway 1: Direct action
  ShowSnackbarAction.execute()
    → ScaffoldMessenger.of(context).showSnackBar(SnackBar(...))

Pathway 2: Stream-based errors
  ThrowSnackBarError.execute() [throws SnackbarException]
  → Error caught by handler
    → SnackbarRepository.showSnackbar({message, ...})
      → Stream emits
        → SnackbarListener receives
          → MiSnackBar.showErrorSnackBar()
```

## Key classes

**ShowSnackbarAction** — Action that directly shows a SnackBar via Flutter's `ScaffoldMessenger`.

**ThrowSnackBarError** — Action that throws `SnackbarException` with message and error code; meant to be caught by error handlers.

**SnackbarRepository** — Manages a broadcast stream of snackbar configs; allows app-level error listeners to emit notifications.

**SnackbarListener** — StreamBuilder widget that watches `SnackbarRepository.snackbarStream` and shows snackbars via `MiSnackBar.showErrorSnackBar()` on new messages.

**MiSnackBar** — UI helper with `showErrorSnackBar(cubit, message)` static method.

## Real code flow

### Pathway 1: Direct action

1. JSON action fires: `{"actionType": "showSnackbar", "message": "Saved", ...}`
2. `ShowSnackbarAction.execute()` reads action config.
3. Resolves `message` from action/data/widgetArgs.
4. If message not null:
   - Clears previous snackbars: `ScaffoldMessenger.of(cubit.context).clearSnackBars()`.
   - Resolves colors via theme helper: `cubit.themeRepository.helper.get()`.
   - Builds `SnackBar` widget with resolved colors, duration, and optional action button.
   - If action button present, tapping invokes associated action via `cubit.invokeAction()`.
   - Shows via `ScaffoldMessenger.of(cubit.context).showSnackBar()`.
5. Returns original data map (no output mutation).

### Pathway 2: Stream-based

1. JSON action fires: `{"actionType": "throwSnackBarError", "message": "...", "errorCode": "..."}`
2. `ThrowSnackBarError.execute()` reads message and errorCode (default: "UI-002").
3. If message not null, throws `SnackbarException(errorCode, message, data)`.
4. Exception caught by app-level error handler.
5. Handler calls `snackbarRepository.showSnackbar({message: ..., ...})`.
6. Repository emits to `snackbarStream` broadcast stream.
7. `SnackbarListener` (at app root) receives via StreamBuilder.
8. Calls `MiSnackBar.showErrorSnackBar(cubit, message)` in `addPostFrameCallback()` (non-blocking).
9. Shows error snackbar via `ScaffoldMessenger`.

## Snackbar configuration

**Direct mode (ShowSnackbarAction):**

```dart
Map actionConfig = {
  "message": "Saved successfully",
  "duration": 3000,  // milliseconds
  "backgroundColor": "green-container",
  "textColor": "onContainer",
  "fontSize": 16,
  "actionButton": {
    "label": "Undo",
    "textColor": "primary",
    "action": {...}
  }
};
```

**Stream mode (SnackbarRepository):**

```dart
snackbarRepository.showSnackbar({
  "message": "An error occurred",
  "duration": 4000,
  "backgroundColor": "error-container",
  "textColor": "onErrorContainer",
});

snackbarRepository.removeSnackbar();  // Emit null to dismiss
```

## Gotchas

- **Color resolution fails silently:** If `backgroundColor` or `textColor` key not found in theme, defaults to white/black (no error thrown).
- **Duration default:** If not specified, defaults to 4 seconds (not constant; may vary).
- **Floating behavior:** Snackbars always use `SnackBarBehavior.floating`; they don't push layout (important for bottom-fixed buttons).
- **Multiple snackbars:** Direct action clears previous snackbars before showing new one (`clearSnackBars()`); stream mode queues via callback queue.
- **Stream mode non-blocking:** `SnackbarListener` uses `addPostFrameCallback()` to avoid blocking the frame.
