# Snackbar Feature

Load when: editing the snackbar/toast system (lib/src/features/snackbar/).

Action-based snackbar system `ShowSnackbarAction` with stream-driven updates via `SnackbarRepository`. Displays styled snackbars with optional action buttons. `SnackbarListener` watches the stream and shows snackbars via MiSnackBar.

## Conventions

Snackbars support message, duration, colors, fontSize, and optional actionButton (label, textColor, action). Color resolution via theme helper (silent default if not found). Snackbar exceptions via `ThrowSnackBarError` action (errorCode default: "UI-002").

## Reference docs

documentation/features/misc-ui.md — full specs for ShowSnackbarAction and ThrowSnackBarError.
