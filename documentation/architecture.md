# JSON-Driven Architecture

mEye is a JSON-driven Flutter widget framework. A JSON config describes a page—`component` keys select widgets, `action`/`actionType` keys select actions—and the dispatch layer turns that JSON into real widgets and behavior. This document covers the three-part dispatch mechanism: **MiFactory** (component registration/resolution), **MiProcessor** (config transformation), and **MiAction** (action execution contract).

## MiFactory

Maintains registries of component builders and resolves component keys to widgets.

**Location:** `lib/src/core/MiFactory.dart`

- **Static maps:** `_coreBuilders` (legacy IMiWidgetBuilder style) and `_coreNewBuilders` (modern Function(ComponentConfig) style). Both populate on init.
- **Key methods:** `build(component, cubit, widgetArgs)` — looks up builder by `component['component']` key, tries _builders first, then _newBuilders; `resolve(component, cubit, widgetArgs)` — recursively processes trees (widgets, conditions, lists).
- **Gotcha:** Two builder styles coexist; newer builders take precedence. Unknown component keys return `null` silently.

## MiProcessor

Abstract interface for transforming configuration data before widget building.

**Location:** `lib/src/core/MiProcessor.dart`

- **Single method:** `process(Map data)` — subclasses override to transform data (e.g., filter, aggregate, validate).
- **Used by:** Cubits call processors to pre-process API responses or page config before passing to MiFactory.
- **Gotcha:** Processor is optional; configs often skip this step and pass raw data to cubit.

## MiAction

Abstract base class for all action execution. Actions are Dart instances that implement a single contract: `execute()`.

**Location:** `lib/src/core/MiAction.dart`

- **Core method:** `execute(MiCubit cubit, Map? widgetArgs, Map action, Map data)` → `FutureOr<Map>` — runs the action logic, updates state, returns modified data.
- **Value resolution:** `resolve()` (shallow or deep, with condition eval), `getValue()` (dot-path lookup in state), `updateValue()` (writes to state). All use `DataUtil` for nested key access.
- **Dispatch flow:** JSON `action` map → `cubit.invokeAction()` → action type matched to subclass → `execute()` runs → state updates → cubit rebuilds.
- **Gotcha:** Actions must return a Map, even if empty; all methods are synchronous or FutureOr to support async actions (API calls, delays).

## Action Dispatch

Actions are looked up by `actionType` key (or `action` key if `actionType` absent). `MiCubit.invokeAction()` matches the string to a registered `MiAction` subclass (e.g., "navigate" → `NavigationAction`, "apiCall" → `ApiCallAction`). The action executes, may update the `data` map in-place, and returns. See [actions.md](../core/actions.md) for all ~30 built-in actions, and [json-authoring-guide.md](../json-authoring-guide.md) for the full dispatch-priority rules (page-level named actions vs. registered classes), `${...}` data binding, and conditionals grammar.

## Package Entry Point

**Location:** `lib/meye.dart`

Exports: theme, constants, enums, core models (`MiException`, `PageState`, `ComponentConfig`), state management (`MiCubit`), action base (`MiAction`), repositories (API, storage, auth, theme, drawer, etc.), helpers, UI components, and pages. Central import for app initialization.

## How the Pieces Fit Together

A JSON page config is loaded (hardcoded or from API via `getPageDataFromAPI()`). `MiCubit.invokeAction()` is called—either to initialize the page (loading data) or in response to a user interaction (button tap, form submission). The action map is resolved recursively: if it's a string, it's looked up in state; if it's a condition, it's evaluated; if it's a list, each item is resolved. Once resolved, the action type is matched to a registered `MiAction` subclass, and `execute()` runs with the cubit, state data, and widget args. The action may call `updateValue()` or `getValue()` to read/write state, make API calls via the injected repository, or trigger side effects (navigation, dialogs). When the action completes, `cubit.emit()` is called with a new state. MiFactory.resolve() then processes the UI config: each `component` key triggers a builder lookup and widget instantiation. Builders receive `ComponentConfig` (config, cubit, widgetArgs) so nested widgets can resolve their own actions and data. User interaction repeats the cycle. See [state-and-models.md](../core/state-and-models.md) for `MiCubit` and `MiState`, [actions.md](../core/actions.md) for action types, and [ui-components/](../core/ui-components/) for component reference.
