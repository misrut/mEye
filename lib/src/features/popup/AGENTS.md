# Popup — rules

Load when: editing popups.

Modal popup system dispatched via JSON actions (ShowPopup/HidePopup) and rendered by MiPopup. State managed by PopupRepository using broadcast stream pattern.

## Conventions

- **Config-driven UI:** MiPopup widget builds from `config` map (title, body, buttons); auto-sets `cancelButtonAction` to hidePopup if missing and not required.
- **Action dispatch:** ShowPopup (actionType: `"showPopup"`) and HidePopup (actionType: `"hidePopup"`) invoke PopupRepository methods; each defines static actionType constant.
- **Repository stream:** PopupRepository broadcasts Map? (config or null) via `popupStream`; null dismisses popup; `setPopup()` to show, `removePopup()` to hide.
- **Tap-to-dismiss:** Tapping outside popup routes cancel action automatically.
- **State access:** `popup` getter returns current config or null.

## Reference docs

See documentation/features/simple-features.md § Popups for config structure (title, body, buttons), button action routing, and required vs. optional button handling.
