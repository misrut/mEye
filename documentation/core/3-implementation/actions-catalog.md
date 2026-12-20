# Actions Catalog

← [Implementation reference](README.md) · [Core hub](../INDEX.md)

Complete listing of all built-in actions (35+) with real parameter names, return behavior, and implementation details.

---

## Navigation & Routing (5 actions)

### NavigationAction

- **Location:** `lib/src/core/actions/NavigationAction.dart`
- **actionType:** `"navigate"`
- **Parameters:**
  - `navigationType` — "push" (await pop), "go", "replace", "pushReplacement", "pop"
  - `pageName` or `pageUrl` — route name or URL
  - `pageArgs` — map of args passed to page cubit
  - `popDataKey` — state key to store pop result (push only)
  - `onPopAction` — action to run when page pops (push only)
  - `refresh` — if true, calls `cubit.init()` before navigation
- **Returns:** `{}` (empty map; side effect is navigation)
- **Gotcha:** "push" awaits the popped result; if `popDataKey` not set, result is lost

### OpenDrawerAction

- **Location:** `lib/src/core/actions/OpenDrawerAction.dart`
- **actionType:** `"openDrawer"`
- **Parameters:** None; no-op if drawer unavailable
- **Returns:** `{}`

### OpenWebViewAction

- **Location:** `lib/src/core/actions/OpenWebViewAction.dart`
- **actionType:** `"openWebView"`
- **Parameters:**
  - `url` or `html` (base64-encoded)
  - `javascriptHandlers` — map of JS function names to action executors
  - `webEventListeners` — event handlers
  - `onCloseAction`, `onCloseDataKey` — cleanup
- **Returns:** `{}`
- **Gotcha:** Requires MiWebViewWidget; HTML must be base64-encoded

### OpenPdfAction

- **Location:** `lib/src/core/actions/OpenPdfAction.dart`
- **actionType:** `"openpdf"`
- **Parameters:**
  - `pdfBase64` — base64-encoded PDF bytes (required)
  - `mode` — "print" or "share" (default: share)
  - `pdfName` — file name for output (default: "document.pdf")
- **Returns:** `{}`

### OpenUrlInWebAction

- **Location:** `lib/src/core/actions/OpenUrlInWebAction.dart`
- **actionType:** `"openUrl"`
- **Parameters:**
  - `url` — target URL
  - `webOpeningBehaviour` — "currentTab" (web only; open in current tab instead of new)
- **Returns:** `{}`
- **Gotcha:** Uses `url_launcher` on mobile/desktop; `window.open()` on web

---

## Data & State Management (6 actions)

### UpdateDataAction

- **Location:** `lib/src/core/actions/UpdateDataAction.dart`
- **actionType:** `"updateData"`
- **Parameters:**
  - `key` — dot-separated state key
  - `value` — new value (deep-resolved from action/data/widgetArgs)
  - `keyInRoot` — if true, updates root data; else widget args
- **Returns:** `{key: value}` — merged back into state
- **Gotcha:** Resolved value may override raw value in config

### UpdateDataInStorageAction

- **Location:** `lib/src/core/actions/UpdateDataInStorageAction.dart`
- **actionType:** `"updateDataInStorage"`
- **Parameters:**
  - `key` — storage key name
  - `value` — value to persist (serialized to string); null deletes key
- **Returns:** `{}`
- **Gotcha:** Requires `cubit.storageRepository`; values are stringified

### UpdateGlobalDataAction

- **Location:** `lib/src/core/actions/UpdateGlobalDataAction.dart`
- **actionType:** `"updateGlobalData"`
- **Parameters:**
  - `key` — dot-separated path in global data
  - `value` — new value (deep-resolved)
- **Returns:** `{}`
- **Gotcha:** Updates `AppBloc.globalData`; affects all pages

### UpdateTextFieldValueAction

- **Location:** `lib/src/core/actions/UpdateTextFieldValueAction.dart`
- **actionType:** `"updateTextFieldValue"`
- **Parameters:**
  - `value` — source key for new text
  - `key` — text field key to update
  - Special case: `"ChatCubit.chatController"` updates chat input
- **Returns:** `{}`
- **Gotcha:** Updates both controller text and state; may trigger listeners

### AddItemToListAction

- **Location:** `lib/src/core/actions/AddItemToListAction.dart`
- **actionType:** `"addItemToList"`
- **Parameters:**
  - `list` — state key of list to add to
  - `item` — item to add (deep-resolved)
  - `index` — optional position (appends if omitted)
- **Returns:** `{list: updatedList}`

### ExecuteJsonAction

- **Location:** `lib/src/core/actions/ExecuteJsonAction.dart`
- **actionType:** `"executeJson"`
- **Parameters:**
  - `json` — state key or action map to execute
- **Returns:** Result of executed action
- **Gotcha:** Useful for dynamic/conditional action dispatch stored in state

---

## List & Collection (4 actions)

### ListManipulatorAction

- **Location:** `lib/src/core/actions/ListManipulatorAction.dart`
- **actionType:** `"listManipulator"`
- **Parameters:**
  - `method` — "add", "remove", "search", "getLastItem"
  - `list` — state key of target list
  - `item` — item to add/remove/search
  - `refreshTextFields` — if true, resets text field controllers for list items
  - `resultKey` — state key to store result (search, getLastItem)
- **Returns:** `{resultKey: result}` or `{list: updated}`

### ListOfMapManipulatorAction

- **Location:** `lib/src/core/actions/ListOfMapManipulatorAction.dart`
- **actionType:** `"manipulateListOfMap"`
- **Parameters:**
  - `method` — "filter" or "search"
  - `list` — state key of list of maps
  - `filterCondition` — map `{mapKey, operator, value}` for conditional filtering
  - `resultKey` — state key to store filtered result
- **Returns:** `{resultKey: filteredList}`

### InitiateIterator

- **Location:** `lib/src/core/actions/InitiateIterator.dart`
- **actionType:** `"initiateIterator"`
- **Parameters:**
  - `list` — source list or state key
  - `listId` — state key to store list
  - `currentItemKey` — state key for current item (default: "currentItem")
- **Returns:** Sets state with list and current item
- **Gotcha:** Throws if list null/empty

### IterateListAction

- **Location:** `lib/src/core/actions/IterateListAction.dart`
- **actionType:** `"iterateList"`
- **Parameters:**
  - `listId` — state key of prepared list (required)
  - `currentItemKey` — state key tracking current item
- **Returns:** `{currentItemKey: nextItem}` or `{"LIST_FINISHED": true}`
- **Gotcha:** Sets "LIST_FINISHED" key when done; action chain can branch on this

### ReorderListAction

- **Location:** `lib/src/core/actions/ReorderListAction.dart`
- **actionType:** `"reorderList"`
- **Parameters:**
  - `reorderListKey` — state key of list to reorder
  - `pageTitle`, `pageItemsApi`, `pageItemCardLine1/Line2` — UI config
  - `pageSaveApi` — endpoint to POST reordered list
- **Returns:** `{}`
- **Gotcha:** Internally navigates to "reorder-list" route; returns reordered list to caller

---

## String & Math (4 actions)

### StringManipulator

- **Location:** `lib/src/core/actions/StringManipulator.dart`
- **actionType:** `"manipulateString"`
- **Parameters:**
  - `method` — "split", "trim", "iterateAndAppend"
  - `input` — source string
  - `split(pattern)` — split on pattern (default: space)
  - `iterateAndAppend` — loop over list, extract `itemKey`, concatenate with separator
  - `result` — state key for output
- **Returns:** `{result: output}`

### BodmasAction

- **Location:** `lib/src/core/actions/BodmasAction.dart`
- **actionType:** `"BODMAS"`
- **Parameters:**
  - `equation` — array `[operator, operand1, operand2]`
  - Operators: `"+"`, `"-"`, `"*"`, `"/"`
  - `result` — state key for result
- **Returns:** `{result: answer}`
- **Gotcha:** Non-numeric operands coerce to 0

### MathAction

- **Location:** `lib/src/core/actions/MathAction.dart`
- **actionType:** `"math"`
- **Parameters:**
  - `operation` — currently only "increment"
  - `operand1`, `operand2` — keys or values (default to 0 if missing)
- **Returns:** `{operand1: incremented}`

---

## Form & Input (4 actions)

### FocusTextFieldAction

- **Location:** `lib/src/core/actions/FocusTextFieldAction.dart`
- **actionType:** `"focusTextField"`
- **Parameters:**
  - `key` — text field key
- **Returns:** `{}`
- **Gotcha:** Silently skips if key not found or FocusNode unavailable

### ValidateFormAction

- **Location:** `lib/src/core/actions/ValidateFormAction.dart`
- **actionType:** `"validateForm"`
- **Parameters:** None (uses `cubit.formKey`)
- **Returns:** `{}`
- **Throws:** `ValidationException` if validation fails

### PickContactAction

- **Location:** `lib/src/core/actions/PickContactAction.dart`
- **actionType:** `"pickContact"`
- **Parameters:**
  - `nameKey` — state key for contact name
  - `phoneKey` — state key for phone (last 10 digits extracted)
- **Returns:** `{nameKey: name, phoneKey: phone}`
- **Gotcha:** Android/iOS only; extracts last 10 digits of phone number

### PickDateAction

- **Location:** `lib/src/core/actions/PickDateAction.dart`
- **actionType:** `"pickDate"`
- **Parameters:**
  - `initialDate` — optional starting date (ISO string YYYY-MM-DD)
  - `stateKey` or `value` — where to store date
  - `then` — optional action to run after date picked
- **Returns:** `{pickedDate: "YYYY-MM-DD", pickedDateTime: DateTime}`

---

## Device & Platform (5 actions)

### ReadDeviceInfoAction

- **Location:** `lib/src/core/actions/ReadDeviceInfoAction.dart`
- **actionType:** `"readDeviceInfo"`
- **Parameters:**
  - `deviceDataKey` — state key for device map (default: "deviceData")
- **Returns:** `{deviceDataKey: {model, osVersion, ...}}`
- **Includes:** Platform-specific data (iOS/Android/web)

### CaptureBrowserDataAction

- **Location:** `lib/src/core/actions/CaptureBrowserDataAction.dart`
- **actionType:** `"captureBrowserData"`
- **Parameters:**
  - `platformKey`, `userAgentKey`, `fingerprintKey` — state keys (with defaults)
- **Returns:** `{platformKey: ..., userAgentKey: ...}`
- **Gotcha:** Web/browser-only

### CaptureUserAgentMobile

- **Location:** `lib/src/core/actions/CaptureUserAgentMobile.dart`
- **actionType:** `"captureUserAgentMobile"`
- **Parameters:** None
- **Returns:** `{}` (currently no-op; `FkUserAgent` plugin disabled)

### ScannerAction

- **Location:** `lib/src/core/actions/ScannerAction.dart`
- **actionType:** `"scanner"`
- **Parameters:**
  - `result` — state key for scanned barcode string
- **Returns:** `{result: scannedCode}`
- **Gotcha:** Launches barcode scanner via `simple_barcode_scanner` plugin; result stored only if scan successful

---

## Flow Control & Delay (2 actions)

### ExecuteAfterDelayAction

- **Location:** `lib/src/core/actions/ExecuteAfterDelayAction.dart`
- **actionType:** `"executeAfterDelay"`
- **Parameters:**
  - `delay` — milliseconds to wait
  - `action` — action to invoke after delay
- **Returns:** `{}`
- **Gotcha:** Non-blocking; returns immediately; scheduled action runs asynchronously

### TimerActions

- **Location:** `lib/src/core/actions/TimerActions.dart`
- **actionType:** `"timer"`
- **Parameters:**
  - `duration` — seconds to count down
  - `startAction`, `endAction` — actions to run at start and end
  - `value` — state key to update with formatted time (MM:SS)
- **Returns:** `{value: "MM:SS"}`
- **Gotcha:** Timer must be cancelled manually or waits until end; affects cubit lifecycle

---

## Clipboard & File Sharing (2 actions)

### CopyAction

- **Location:** `lib/src/core/actions/CopyAction.dart`
- **actionType:** `"copyToClipboard"`
- **Parameters:**
  - `copyText` — text to copy
- **Returns:** `{}`
- **Side effect:** Shows toast "Copied to clipboard !"

### ShareAction

- **Location:** `lib/src/core/actions/ShareAction.dart`
- **actionType:** `"share"`
- **Parameters:**
  - `text` — share message
  - `image` or `base64Image` — image source (URL or base64)
  - `pdf` or `xlsx` — base64-encoded files with `pdfName`, `xlsxName`
- **Returns:** `{}`
- **Gotcha:** Base64 files written to temp directory; iOS pops up centered (requires media query)

---

## API & HTTP (1 action)

### ApiCallAction

- **Location:** `lib/src/core/actions/ApiCallAction.dart`
- **actionType:** `"apiCall"`
- **Parameters:**
  - `path` — API endpoint
  - `data` — request body (resolved, keys auto-stripped of `${}`)
  - `customHeaders` — optional header overrides
  - `stateKey` — where to store response
  - `innerKey` — extract nested field from response
  - `errorHandling` — map `{statusCode: action}` for error branches
  - `waitForResponse` — if false, fire-and-forget mode
- **Returns:** `{stateKey: response}`
- **Gotcha:** 200+ status still checked via `exceptionHandler.successCode`; non-success throws after running error action if provided

---

## Environment & Configuration (1 action)

### EnvReadAction

- **Location:** `lib/src/core/actions/EnvReadAction.dart`
- **actionType:** `"envRead"`
- **Parameters:**
  - `envKey` — environment variable name (from .env)
  - `key` — state key to store value
- **Returns:** `{key: value}`
- **Gotcha:** Auto-casts to int/double if parseable; throws if key not found

---

## App Lifecycle (1 action)

### RestartAppAction

- **Location:** `lib/src/core/actions/RestartAppAction.dart`
- **actionType:** `"restartApp"`
- **Parameters:** None
- **Returns:** Does not return (triggers app restart)
- **Side effect:** Emits `AppStarted()` to `AppBloc`; app re-initializes

---

## Printing (1 action)

### PrintAction

- **Location:** `misrut_commerce` package, `lib/src/print/PrintAction.dart` (moved out of mEye; registered by the Misrut extension)
- **actionType:** `"print"`
- **Parameters:**
  - `documentType` — currently hardcoded to "orderInvoice"
  - `orderData` — order info (resolved from state)
  - `merchData` — merchant info (resolved from state)
- **Returns:** `{}`
- **Gotcha:** Only supports invoice printing; other types need addition

---

## Summary

**Total: 35+ built-in actions** covering navigation, state, data, forms, device, files, API, and printing. All follow the `MiAction` contract and are dispatched by `MiCubit.invokeAction()`.

For detailed parameter names and usage, see source files in `lib/src/core/actions/`.

← Back to [Implementation reference](README.md)
