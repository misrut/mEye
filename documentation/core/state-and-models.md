# Core State and Data Models

Core state management and page data models for the JSON-driven UI architecture. `MiCubit<T>` orchestrates actions and state, `MiState` holds runtime data and UI config, and supporting models define widget parameters and user data.

## MiCubit

Base BLoC extending Cubit that manages page/screen state, action execution, and error handling. Integrates repositories (auth, API, storage, theme, etc.), text field controllers, and delegates actions to registered processors.

**Location:** `lib/src/core/cubit/MiCubit.dart`

- Abstract class — subclass for each page; must pass `BuildContext` to extract repositories.
- Key methods: `getPageDataFromAPI()` (load from JSON), `invokeAction()` (execute actions), `resolve()` (evaluate expressions), `handleError()` (dispatch exceptions).
- Maintains registries: `textFieldControllers`, `textFieldFocusNodes`, `formKey`, `formKeySecondary`.
- **Gotcha:** Actions are resolved recursively (string lookup → config, condition eval, list sequencing) before execution; subclasses override `invokeCustomAction()` for page-specific logic.

## MiState

Immutable state container holding runtime data, UI config, page arguments, built widget, and page state status. Used throughout cubit for state updates via `copyWith()`.

**Location:** `lib/src/core/cubit/MiState.dart`

- Fields: `data` (runtime map), `uiConfig` (JSON blueprint), `pageArgs` (page constructor args), `ui` (built widget), `pageState` (enum), `stateMessage`, `updates` (change counter).
- Factory: `MiState.init()` for initial state; `copyWith()` for immutable updates.
- **Gotcha:** `updates` counter increments on every state change to force rebuilds even when other fields unchanged.

## PageState

Enum tracking page lifecycle during initialization and user interaction: loading, error, success, plus silent variants for non-blocking updates.

**Location:** `lib/src/core/models/PageState.dart`

- Values: `loading`, `silentLoading`, `error`, `silentError`, `success`, `silentSuccess`.
- "Silent" variants show snackbar or skip UI; normal variants show full loader/error screen.

## StateVariable

Generic wrapper pairing a name with an initial value for component internal state (e.g., collapsed/expanded toggle). Used by stateful widgets instead of cubit state.

**Location:** `lib/src/core/models/StateVariable.dart`

- Constructor: `StateVariable<T>(String name, T value)`.
- No logic; just data holder for UI toggles and internal widget state.

## ComponentConfig

Configuration bundle passed to widget builders containing JSON config, cubit reference, and widget arguments (list index, parent data, etc.).

**Location:** `lib/src/core/models/ComponentConfig.dart`

- Fields: `config` (JSON blueprint), `cubit` (state manager), `widgetArgs` (context from parent).
- Enables builders to construct widgets with full context passed down the tree.

## Param

Type-safe widget parameter declaration with optional default value and transformation function.

**Location:** `lib/src/core/models/Param.dart`

- Generic: `Param<T, E>` where T is return type, E is input type from JSON.
- Fields: `key` (param name), `defaultValue`, `helper` (transform fn), `nullable`, `requiresBuild`.
- Used by builders to declare strongly-typed param schemas while UI config stays JSON.
- Replaces deprecated `ParamDeprecated`.

## ParamDeprecated

Deprecated parameter class with less type safety (positional args). Scheduled for removal by end February 2025.

**Location:** `lib/src/core/models/ParamDeprecated.dart`

- Do NOT use in new code; migrate to `Param` instead.
- Static factory `nullable()` returns param only if value/defaultValue non-null, else null.

## User

Immutable data model for authenticated user. Wraps user data map with typed accessors for common fields.

**Location:** `lib/src/core/models/User.dart`

- Constructor: `User({Map data, MiDataKeys keys = MiDataKeys.defaults})`, factory `User.fromJson()`, constant `User.empty`.
- Getters: `isEmpty`, `role` (MERCH_ROLE), `userId`, `merchId`, `userType`, `merchantType`. All read `data` through `keys` (see MiDataKeys below).
- **Gotcha:** `isEmpty` checks `data[keys.userId] == null` (default `USER_ID`) to determine authentication status.

## MiDataKeys

Immutable key schema for identity/session data, in `lib/src/core/config/MiDataKeys.dart`. Full field list and injection points are in [repositories.md](./repositories.md#midatakeys).

- Defaults equal the existing literals, so behaviour is unchanged unless you inject custom keys.
- Injected via the optional named constructor param `dataKeys` (repositories) or `keys` (`User`). There is no `context.maybeRead` lookup for this class.
- **Gotcha:** `userStorageKey` (`USER_ID`) and `tokenStorageKey` (`TOKEN`) are secure-storage keys. Changing them logs every installed user out.
