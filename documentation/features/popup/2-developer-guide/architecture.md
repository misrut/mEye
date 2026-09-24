# Popups Architecture

## PopupRepository

**Location:** `lib/src/features/popup/repositories/PopupRepository.dart`

- Holds `_popup` state and broadcast StreamController<Map?> 
- `popupStream` (getter) — emits config map or null
- `popup` (getter) — current popup or null
- `setPopup(Map popup)` — broadcast new config
- `removePopup()` — broadcast null (dismisses)
- `init()` — initialize stream with null

## ShowPopup Action

**Location:** `lib/src/features/popup/actions/ShowPopup.dart`

**actionType key:** `"showPopup"`

- Takes `action['popup']` (map config)
- Calls `popupRepository.setPopup(popup)` with widgetArgs
- Config map passed to MiPopup component

## HidePopup Action

**Location:** `lib/src/features/popup/actions/HidePopup.dart`

**actionType key:** `"hidePopup"`

- No params; calls `popupRepository.removePopup()`
- Broadcasts null to stream; listeners hide popup

## MiPopup Component

**Location:** `lib/src/features/popup/ui/MiPopup.dart`

Renders popup from config map. Params (all resolved via theme helper):
- `title` (string) — dialog header
- `bodyText` (string) — message
- `textField` (map, optional) — input field config:
  - `label`, `fontSize`, `value`, `valueType`, `fillColor`, `borderColor`, `isRequired`, `validationRegex`, `validationMessage`, `onChangedAction`
  - Uses MiTextFormField.internal()
- Button configs:
  - `cancelButtonAction` — action to invoke on cancel (auto-set to hidePopup if null and required != true)
  - `cancelButtonLabel` (default: "Cancel"), `cancelButtonColor` (default: red), `cancelButtonLabelColor`
  - `saveButtonAction` — action to invoke on save
  - `saveButtonLabel`, `saveButtonColor` (default: accent), `saveButtonLabelColor`
  - `required` — if true, hide cancel button + prevent dismiss on outside tap
- Layout: centered container (414px on web, auto on mobile) with dark overlay (0.35 opacity)
- Tap outside → runs cancelButtonAction + hidePopup
- Cancel button → runs cancelButtonAction + hidePopup
- Save button → validates form, runs saveButtonAction + hidePopup

**Gotcha:** form validation key is `cubit.formKeySecondary` (not primary); save button checks form before invoking action

## Config Example

```json
{
  "actionType": "showPopup",
  "popup": {
    "title": "Confirm Delete",
    "bodyText": "This action cannot be undone.",
    "cancelButtonAction": { "actionType": "navigate", "pageUrl": "/home" },
    "cancelButtonLabel": "Keep it",
    "saveButtonAction": { "actionType": "deleteItem", "itemId": 42 },
    "saveButtonLabel": "Delete",
    "saveButtonColor": "red"
  }
}
```
