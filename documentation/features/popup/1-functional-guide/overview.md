# Popups Overview

## What It Does

Popup is a full-screen overlay dialog that renders from a config map. Displays title, body text, optional text input, and action buttons (cancel/save). Tap outside dismisses (runs cancel action). ShowPopup action broadcasts config to stream; HidePopup removes popup.

## Why It's Isolated

Popups are stateless UI that lives in a repository stream—no Cubit dependency. Action dispatchers (ShowPopup/HidePopup) are thin bridges. The config-driven approach lets host apps show arbitrary popups from JSON or code without rebuilding meye.

## Real Usage

JSON action: `{"actionType": "showPopup", "popup": {"title": "Confirm?", "bodyText": "Delete item?", "saveButtonAction": {...}}}`. Popup appears full-screen with dark overlay. User taps cancel (outside or button) → runs cancelButtonAction + hidePopup. User taps save → validates form, runs saveButtonAction + hidePopup.
