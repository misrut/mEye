# Core Architecture

← [Developer guide](README.md) · [Core hub](../INDEX.md)

Real dispatch mechanism and data flow in mEye's JSON→widget translation layer.

---

## The Three Layers

### Layer 1: MiFactory (Component Resolution)

**File:** `lib/src/core/MiFactory.dart`

Maintains two maps of builders:

```dart
Map<String, IMiWidgetBuilder> _builders;        // legacy style
Map<String, Widget Function(ComponentConfig)> _newBuilders;  // modern style
```

**Build flow:**

```
invokeAction() -> resolve config -> MiFactory.resolve() 
  -> lookup "component" key in _newBuilders (first) or _builders (fallback)
  -> builder.build(ComponentConfig) 
  -> Widget instance
```

**Key methods:**
- `build(component, cubit, widgetArgs)` — single widget
- `resolve(component, cubit, widgetArgs)` — recursive tree (processes lists, conditions, nested)

**Gotcha:** Two styles coexist; new style takes precedence. Unknown component keys return `null` silently—no exception, widget just doesn't render.

---

### Layer 2: MiProcessor (Optional Data Transform)

**File:** `lib/src/core/MiProcessor.dart`

Single abstract method:

```dart
abstract class MiProcessor {
  Map process(Map data);
}
```

**Usage:** Cubits may call processor before passing data to factory:

```dart
// In custom cubit
var processed = processor?.process(rawData) ?? rawData;
var state = MiState.init(data: processed, uiConfig: config);
```

**Gotcha:** Processor is optional; most configs skip this and pass raw API response to MiFactory.

---

### Layer 3: MiAction (Executable Behavior)

**File:** `lib/src/core/MiAction.dart`

Base class for all actions. Every action override `execute()`:

```dart
abstract class MiAction {
  FutureOr<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  );
}
```

**Value resolution helpers** (used by actions):

- `resolve(value, cubit, data, widgetArgs, {deep, canReturnNull})` 
  — shallow string key lookup OR deep template + conditional eval
- `getValue(key, cubit, data, widgetArgs)` 
  — dot-path lookup in state (e.g., `"user.name"`)
- `updateValue(key, value, data, widgetArgs, context)` 
  — nested write (creates maps/lists as needed)

**Action dispatch** in `MiCubit.invokeAction()`:

```
action.actionType or action.action key 
  -> match string to registered subclass 
  -> invoke subclass.execute() 
  -> catch exceptions (ValidationException, SnackbarException, DoNothingException)
  -> handleError() routes to UI feedback
  -> emit new state -> rebuild
```

---

## MiCubit: The Orchestrator

**File:** `lib/src/core/cubit/MiCubit.dart`

Extends Bloc Cubit<MiState>. Manages:

| Responsibility | Details |
|---|---|
| **Data loading** | `getPageDataFromAPI()` fetches JSON config or bundled data |
| **State management** | `data`, `uiConfig`, `pageState` in MiState; emits on changes |
| **Action dispatch** | `invokeAction(action)` resolves and executes actions |
| **Value resolution** | `resolve()` evaluates template strings, conditions |
| **Error handling** | `handleError()` catches MiException subclasses; routes to UI |
| **Repository injection** | Reads from context: `APIRepository`, `StorageRepository`, `IAuthRepository`, etc. |
| **UI helpers** | Manages `textFieldControllers`, `textFieldFocusNodes`, `formKey` |

**Key method: invokeAction(action)**

```dart
// Pseudo-code
invokeAction(Map? action) async {
  if (action is String) action = data[action];  // named action in state
  if (action is Map && action['condition'] != null) {
    action = evaluateCondition(action);  // returns true/false branch
  }
  if (action is List) {
    for (var a in action) await invokeAction(a);  // sequence actions
    return;
  }
  
  var actionType = action['actionType'] ?? action['action'];
  var handler = getActionHandler(actionType);  // lookup by type
  
  try {
    var result = await handler.execute(this, widgetArgs, action, data);
    emit(state.copyWith(data: {...data, ...result}));
  } catch (e) {
    handleError(e);
  }
}
```

**Repositories** injected from context:

- `appRepository` — config loading
- `apiRepository` — HTTP (with token inject, error logging)
- `authRepository` — login/logout
- `storageRepository` — encrypted local storage
- `themeRepository` — colors, fonts, theme data
- `userRepository` — cached user model
- `drawerRepository`, `popupRepository`, `snackbarRepository` — feature-specific

---

## MiState: Immutable Snapshot

**File:** `lib/src/core/cubit/MiState.dart`

```dart
class MiState extends Equatable {
  final Map data;                      // runtime state
  final Map uiConfig;                  // JSON blueprint
  final Map? pageArgs;                 // constructor args
  final Widget? ui;                    // built widget tree
  final PageState pageState;           // loading, error, success, ...
  final String? stateMessage;          // error message or toast text
  final int updates;                   // counter to force rebuild
  
  MiState copyWith({...}) => MiState(...);
}
```

**Gotcha:** `updates` increments on every emit to force rebuilds even if data/config unchanged (Equatable may short-circuit).

---

## Data Flow Diagram

```
Load JSON (API or bundled)
         |
         v
   MiCubit.init()
         |
         v
   Emit MiState(data, uiConfig, pageState: loading)
         |
         v
   Widget builds -> MiFactory.resolve(uiConfig)
         |
         v
   User taps button with action:
   {actionType: "navigate", pageName: "home"}
         |
         v
   MiCubit.invokeAction() resolves action
         |
         v
   NavigationAction.execute() runs
   (may update data, call API)
         |
         v
   MiCubit emits new MiState(data: ..., pageState: ...)
         |
         v
   Widget rebuilds -> MiFactory.resolve(uiConfig) with new data
```

---

## Template String & Conditional Resolution

**DataUtil.resolveValue()** processes `${...}` templates:

```
Input:  "${user.name} has ${items.length} items"
State:  {user: {name: "Alice"}, items: [1, 2, 3]}
Output: "Alice has 3 items"
```

Supports dot notation, array indices, and prefixes:
- `${root.data}` — page state data
- `${global.user}` — AppBloc global data
- `${storage.token}` — encrypted storage

**ConditionalsUtil.resolveCondition()** evaluates:

```json
{
  "condition": {
    "operator": "equalsTo",
    "key": "role",
    "value": "admin"
  },
  "true": {...},
  "false": {...}
}
```

Returns the matched branch result (not the condition itself).

---

## Action Registration

**In MiCubit constructor** (pseudo-code):

```dart
getActionHandler(String actionType) {
  switch (actionType) {
    case "navigate":
      return NavigationAction();
    case "apiCall":
      return ApiCallAction();
    case "updateData":
      return UpdateDataAction();
    // ... 30+ more actions ...
    default:
      throw "Unknown action type: $actionType";
  }
}
```

Custom cubits override `invokeCustomAction()` for page-specific actions.

---

## For Extensions

- [Extending](extending.md) — checklist for new action or repository
- [Conventions](conventions.md) — naming and folder rules

← Back to [Developer guide](README.md)
