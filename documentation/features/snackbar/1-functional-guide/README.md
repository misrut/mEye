# Snackbar & Toast — Functional Guide

Lightweight notification system for displaying brief, non-blocking messages. Two modes: direct `showSnackbar` action for user-triggered alerts, and stream-based `SnackbarRepository` for app-level error notifications.

## Quick start

Show a snackbar via action:

```json
{
  "actionType": "showSnackbar",
  "message": "Successfully saved",
  "duration": 3000,
  "backgroundColor": "green-container",
  "textColor": "onContainer"
}
```

Or throw an error that surfaces as a snackbar:

```json
{
  "actionType": "throwSnackBarError",
  "message": "Something went wrong",
  "errorCode": "SAVE-001"
}
```

**Key concept:** Snackbars are floating, non-modal notifications that auto-dismiss or can have action buttons.
