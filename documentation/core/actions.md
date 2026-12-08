# Core Actions

Generic, reusable action classes triggered by JSON-driven `action` config maps. Actions are dispatched via `MiAction` (base class with `execute()` method, value resolution helpers) and invoked through `MiProcessor` and `MiCubit.invokeAction()`. Each action transforms state or triggers side effects, updating the `data` map as it flows through the action chain.

## Navigation & Routing

### NavigationAction

Navigate between pages using GoRouter (push, go, replace, pop).

**Location:** `lib/src/core/actions/NavigationAction.dart`

**actionType key:** `"navigate"`

- `navigationType` — "push" (await result), "go", "replace", "pushReplacement", or "pop"
- `pageName`/`pageUrl` — route name or URL; `pageArgs` passed as extras
- `popDataKey` (on push) — store popped result in state at this key; `onPopAction` runs on pop
- **Gotcha:** push waits for pop; result stored only if `popDataKey` set; `refresh: true` calls `cubit.init()`

### OpenDrawerAction

Open the Scaffold drawer if present.

**Location:** `lib/src/core/actions/OpenDrawerAction.dart`

**actionType key:** `"openDrawer"`

- No required params; silently does nothing if drawer unavailable
- Side effect: calls `Scaffold.of(context).openDrawer()`

### OpenWebViewAction

Launch a custom WebView displaying HTML or URL, with optional JS handlers and event listeners.

**Location:** `lib/src/core/actions/OpenWebViewAction.dart`

**actionType key:** `"openWebView"`

- `url` or `html` (base64-encoded) — content to display
- `javascriptHandlers`, `webEventListeners`, `onCloseAction`, `onCloseDataKey` — JS interop & lifecycle
- Pushes `MiWebViewWidget` route

### OpenUrlInWebAction

Launch URL in external app (or current tab on web).

**Location:** `lib/src/core/actions/OpenUrlInWebAction.dart`

**actionType key:** `"openUrl"`

- `url` — target URL
- `webOpeningBehaviour: "currentTab"` — on web, opens in current tab instead of new tab
- Uses `url_launcher` on mobile/desktop; `window.open()` on web

### OpenPdfAction

Display PDF from base64, with print or share options.

**Location:** `lib/src/core/actions/OpenPdfAction.dart`

**actionType key:** `"openpdf"`

- `pdfBase64` — base64-encoded PDF bytes
- `mode: "print"` or `"share"` (default) — launches print dialog or share sheet
- `pdfName` — file name (default: "document.pdf")

## Data Management & State Updates

### UpdateDataAction

Update state data at a key path (scoped to widget args or root).

**Location:** `lib/src/core/actions/UpdateDataAction.dart`

**actionType key:** `"updateData"`

- `key` — state key to update
- `value` — new value (deep-resolved from action/data/widgetArgs)
- `keyInRoot: true` — update root data, not widget args; default is false

### UpdateDataInStorageAction

Persist state value to encrypted storage (Flutter Secure Storage).

**Location:** `lib/src/core/actions/UpdateDataInStorageAction.dart`

**actionType key:** `"updateDataInStorage"`

- `key` — storage key
- `value` — value to persist (serialized to string); null deletes key
- **Gotcha:** requires `cubit.storageRepository`

### UpdateGlobalDataAction

Update app-wide global state (accessed via `AppBloc.globalData`).

**Location:** `lib/src/core/actions/UpdateGlobalDataAction.dart`

**actionType key:** `"updateGlobalData"`

- `key` — dot-separated path in global data map
- `value` — new value (deep-resolved)

### UpdateTextFieldValueAction

Set text in a managed TextField controller and update state.

**Location:** `lib/src/core/actions/UpdateTextFieldValueAction.dart`

**actionType key:** `"updateTextFieldValue"`

- `value` — source key for new text
- `key` — text field key to update; special case for `ChatCubit.chatController`
- Updates both controller text and state

## List & Collection Manipulation

### ListManipulatorAction

Perform list operations: add, remove, search, get last item.

**Location:** `lib/src/core/actions/ListManipulatorAction.dart`

**actionType key:** `"listManipulator"`

- `method` — "add", "remove", "search", "getLastItem"
- `list` — state key referencing list
- `item` — item to add/remove (resolved from action/data)
- `refreshTextFields: true` — resets & repopulates TextField controllers for list items

### ListOfMapManipulatorAction

Filter or search a list of maps.

**Location:** `lib/src/core/actions/ListOfMapManipulatorAction.dart`

**actionType key:** `"manipulateListOfMap"`

- `method` — "filter" or "search"
- `filterCondition` — `{mapKey, operator, value}` for conditional filtering
- `resultKey` — state key to store filtered result

### InitiateIterator

Prepare a list for iteration; stores list in state and resets current item.

**Location:** `lib/src/core/actions/InitiateIterator.dart`

**actionType key:** `"initiateIterator"`

- `list` — source list or state key
- `listId` — state key to store list
- `currentItemKey` — state key for current item (default: "currentItem")
- **Gotcha:** throws if list null/empty

### IterateListAction

Advance to next item in a prepared list; sets "LIST_FINISHED" when done.

**Location:** `lib/src/core/actions/IterateListAction.dart`

**actionType key:** `"iterateList"`

- `listId` — state key of prepared list (required)
- `currentItemKey` — state key tracking current item
- Side effect: updates current item on each call, or marks "LIST_FINISHED"

### ReorderListAction

Navigate to a reorder-list page for drag-reordering items.

**Location:** `lib/src/core/actions/ReorderListAction.dart`

**actionType key:** `"reorderList"`

- `reorderListKey`, `pageTitle`, `pageItemsApi`, `pageItemCardLine1/Line2`, `pageSaveApi` — page config
- Internally calls navigate action to "reorder-list" route

## String & Text Operations

### StringManipulator

Split, trim, or iterate-and-append string operations.

**Location:** `lib/src/core/actions/StringManipulator.dart`

**actionType key:** `"manipulateString"`

- `method` — "split", "trim", or "iterateAndAppend"
- `split(pattern)` — split string on pattern (default: space)
- `iterateAndAppend` — loop list, extract `itemKey`, concatenate with separator
- `result` — state key for output

## Math & Calculations

### BodmasAction

Evaluate arithmetic: `+`, `-`, `*`, `/` on two operands.

**Location:** `lib/src/core/actions/BodmasAction.dart`

**actionType key:** `"BODMAS"`

- `equation` — array `[operator, operand1, operand2]`; operands can be keys (resolved) or literals
- `result` — state key for result
- **Gotcha:** non-numeric operands coerce to 0

### MathAction

Increment an operand; currently only supports "increment" operation.

**Location:** `lib/src/core/actions/MathAction.dart`

**actionType key:** `"math"`

- `operation: "increment"` — increments `operand1` and stores back
- `operand1`, `operand2` — keys or values (default to 0 if missing)

## Form & Input

### FocusTextFieldAction

Request focus on a TextField by key.

**Location:** `lib/src/core/actions/FocusTextFieldAction.dart`

**actionType key:** `"focusTextField"`

- `key` — text field key
- Checks `cubit.textFieldFocusNodes` for FocusNode and calls `requestFocus()`
- **Gotcha:** silently skips if key not found or node cannot request focus

### ValidateFormAction

Run form validation (calls `formKey.currentState.validate()`).

- `target` — optional. `"sheet"` validates the open bottom sheet that was shown with `"form": true` (see `defaultBottomSheet`) instead of the page form. If no such sheet is open it does nothing.

**Location:** `lib/src/core/actions/ValidateFormAction.dart`

**actionType key:** `"validateForm"`

- No params; throws `ValidationException` if validation fails
- Used to gate action chains on form validity

### PickContactAction

Launch native contact picker, extract name and phone (last 10 digits).

**Location:** `lib/src/core/actions/PickContactAction.dart`

**actionType key:** `"pickContact"`

- `nameKey`, `phoneKey` — state keys to store results
- Requests contacts permission on first run
- **Gotcha:** Android/iOS only; extracts last 10 digits of phone

### PickDateAction

Show date picker, store result as ISO string (YYYY-MM-DD).

**Location:** `lib/src/core/actions/PickDateAction.dart`

**actionType key:** `"pickDate"`

- `initialDate` — optional starting date (ISO string)
- `stateKey` or `value` — where to store date; `widgetArgs` also updated
- `then` — optional action to run after date picked
- Also stores `pickedDate` and `pickedDateTime` keys in state

## Device, Platform & Hardware

### ReadDeviceInfoAction

Capture device info (model, OS, version, etc.) as a map.

**Location:** `lib/src/core/actions/ReadDeviceInfoAction.dart`

**actionType key:** `"readDeviceInfo"`

- `deviceDataKey` — state key for device map (default: "deviceData")
- Includes model, OS version, features on Android/iOS; browser info on web
- Conditional on platform (kIsWeb, Android, iOS)

### CaptureBrowserDataAction

Capture browser/platform info (user agent, fingerprint, OS name) on web.

**Location:** `lib/src/core/actions/CaptureBrowserDataAction.dart`

**actionType key:** `"captureBrowserData"`

- `platformKey`, `userAgentKey`, `fingerprintKey` — state keys (with defaults)
- Reads from JS context & `ClientInformation` plugin
- Web/browser-only

### CaptureUserAgentMobile

Stub for mobile user agent extraction (currently commented out, no-op).

**Location:** `lib/src/core/actions/CaptureUserAgentMobile.dart`

**actionType key:** `"captureUserAgentMobile"`

- No-op; code references disabled `FkUserAgent` plugin

### ScannerAction

Launch barcode scanner, store result in state.

**Location:** `lib/src/core/actions/ScannerAction.dart`

**actionType key:** `"scanner"`

- `result` — state key for scanned barcode string
- Uses `simple_barcode_scanner` plugin; pushes scanner route
- **Gotcha:** result stored only if scan successful (string returned)

## Data Processing & Execution Flow

### ExecuteJsonAction

Deserialize and execute an action from a JSON map in state.

**Location:** `lib/src/core/actions/ExecuteJsonAction.dart`

**actionType key:** `"executeJson"`

- `json` — state key or action map to execute as an action
- Useful for conditional or dynamic action dispatch
- Result updates state

### ExecuteAfterDelayAction

Schedule an action to run after a delay (milliseconds).

**Location:** `lib/src/core/actions/ExecuteAfterDelayAction.dart`

**actionType key:** `"executeAfterDelay"`

- `delay` — milliseconds to wait
- `action` — action to invoke after delay
- Non-blocking; returns immediately; scheduled action runs asynchronously

### TimerAction

Run a countdown timer, periodically updating state and triggering start/end actions.

**Location:** `lib/src/core/actions/TimerActions.dart`

**actionType key:** `"timer"`

- `duration` — seconds to count down
- `startAction`, `endAction` — actions to run at start and end
- `value` — state key to update with formatted time (MM:SS)
- **Gotcha:** timer.cancel() must be called manually or waits until end

## Clipboard & File Sharing

### CopyAction

Copy text to clipboard; shows toast confirmation.

**Location:** `lib/src/core/actions/CopyAction.dart`

**actionType key:** `"copyToClipboard"`

- `copyText` — text to copy
- Shows Fluttertoast "Copied to clipboard !" message

### ShareAction

Share text, image, PDF, or XLSX via native share sheet.

**Location:** `lib/src/core/actions/ShareAction.dart`

**actionType key:** `"share"`

- `text` — share message
- `image`, `base64Image` — image source (URL or base64)
- `pdf`, `xlsx` — base64-encoded files with `pdfName`, `xlsxName`
- On iOS, pops up centered (requires `sharePositionOrigin` from media query)
- **Gotcha:** base64 files written to temp directory; handles multiple input types sequentially

## API & HTTP Communication

### ApiCallAction

Make HTTP POST request via `cubit.apiRepository`; handle success/error with branching actions.

**Location:** `lib/src/core/actions/ApiCallAction.dart`

**actionType key:** `"apiCall"`

- `path` — API endpoint
- `data` — request body (resolved, keys auto-stripped of `${}`)
- `customHeaders` — optional header overrides
- `stateKey` — where to store response; `innerKey` extracts nested field
- `errorHandling` — map `{statusCode: action}` for error branches
- `waitForResponse: false` — fire-and-forget mode
- **Gotcha:** 200+ status still checked via `exceptionHandler.successCode`; non-success throws after running error action if provided

## Environment & Configuration

### EnvReadAction

Read environment variable (from .env via `flutter_dotenv`), auto-parse to int/double.

**Location:** `lib/src/core/actions/EnvReadAction.dart`

**actionType key:** `"envRead"`

- `envKey` — environment variable name
- `key` — state key to store value
- Auto-casts to int or double if parseable; throws if key not found

## App Lifecycle & Control

### RestartAppAction

Restart the entire app by emitting `AppStarted()` event to `AppBloc`.

**Location:** `lib/src/core/actions/RestartAppAction.dart`

**actionType key:** `"restartApp"`

- No params; triggers app re-initialization
- Useful for logout, config reload, or hard refresh

## Printing

### PrintAction

Print order invoices (currently hardcoded to "orderInvoice" type).

**Location:** `lib/src/core/actions/PrintAction.dart`

**actionType key:** `"print"`

- `documentType: "orderInvoice"` — invoice type (extensible)
- `orderData`, `merchData` — resolved from state, passed to `PrintUtil`
- **Gotcha:** only supports invoice printing; other types would need addition
