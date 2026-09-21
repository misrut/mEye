# Core Concepts

← [Functional guide](README.md) · [Core hub](../INDEX.md)

Key terms used across mEye core. Each maps to code in `lib/src/core/`.

---

## MiFactory

**Component registry and builder resolver.** Maintains two maps:
- `_builders` — legacy style (IMiWidgetBuilder interface)
- `_newBuilders` — modern style (Function(ComponentConfig))

When you write `"component": "MiText"`, MiFactory looks up the builder and instantiates the widget.

---

## MiProcessor

**Optional data transformer.** Single abstract method: `process(Map data)`. Subclasses override to filter, validate, or aggregate data before MiFactory sees it.

**Used by:** Cubits pre-process API responses or bulk config.

---

## MiAction

**Base class for all executable behavior.** Every action (navigate, update state, API call) is a subclass with `execute(cubit, widgetArgs, action, data)`.

Actions:
- Read state via `getValue(key)`
- Update state via `updateValue(key, value)`
- Return modified data map (may be empty)
- Can be sync or async (FutureOr)

---

## MiCubit

**Page-level state manager** (extends Bloc Cubit). Orchestrates:
- Loading data via API or bundled JSON
- Resolving template strings (e.g., `${userName}`)
- Dispatching actions to handlers
- Managing text field controllers and form keys
- Emitting state changes to trigger rebuilds

Every page has its own MiCubit subclass.

---

## MiState

**Immutable state snapshot** containing:
- `data` — runtime map (user input, API response, computed values)
- `uiConfig` — JSON blueprint (component definitions, actions)
- `pageArgs` — constructor arguments passed to page
- `ui` — built widget tree
- `pageState` — enum (loading, error, success, etc.)

State changes via `copyWith()`.

---

## ComponentConfig

**Bundle passed to widget builders** containing:
- `config` — JSON for this component
- `cubit` — reference to state manager (access `getData()`, `invokeAction()`)
- `widgetArgs` — context from parent (list index, loop variable, etc.)

---

## MiException & Subclasses

**Error hierarchy:**
- `MiException` — base; code, message, optional data
- `ValidationException` — form validation failure
- `SnackbarException` — display non-blocking error toast
- `DoNothingException` — silently halt (no UI feedback)

Caught by `MiCubit.handleError()` and routed to appropriate UI feedback.

---

## PageState Enum

Status during page lifecycle:
- `loading` — show full-screen spinner
- `silentLoading` — update in background
- `error` — show error screen
- `silentError` — show snackbar, emit `silentSuccess` after 2s
- `success` — show normal content
- `silentSuccess` — no visual change

---

## Template Strings

`${key}` in JSON resolves to state value. Supports:
- Dot notation: `${user.name}`
- Array index: `${items[0].price}`
- Prefixes: `${global.theme}`, `${storage.token}`, `${root.data}`

---

## Conditional Expression

Map with `condition` key evaluated before action/value assignment:

```json
{
  "condition": {
    "operator": "equalsTo",
    "key": "role",
    "value": "admin"
  },
  "true": { /* show if condition matches */ },
  "false": { /* show if condition fails */ }
}
```

Supports: `equalsTo`, `smallerThan`, `in`, `isEmpty`, `match`, `and`, `or`, `platform`.

---

## Action Dispatch

JSON action map → registered MiAction subclass → `execute()` runs:

1. `cubit.invokeAction(action)` is called (user tap or init)
2. Action type (e.g., `"navigate"`) is matched to class (e.g., `NavigationAction`)
3. `execute()` runs, may update state or trigger side effect
4. Cubit emits new state; UI rebuilds

---

## For More

- [Actions catalog](../actions.md) — all 35 built-in actions
- [Exceptions detail](../exceptions.md)
- [Repositories](../repositories.md) — data access layers (API, storage, auth)
- [State & models](../state-and-models.md) — MiState, PageState, ComponentConfig

← Back to [Functional guide](README.md)
