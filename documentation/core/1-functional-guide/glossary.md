# Glossary

← [Functional guide](README.md) · [Core hub](../INDEX.md)

Quick definitions of mEye core terms.

---

| Term | Definition |
|------|-----------|
| **Action** | Executable behavior triggered by user interaction or page init. Subclass of MiAction. |
| **ActionType** | String key matching action class (e.g., "navigate" → NavigationAction). |
| **Component** | UI widget type (e.g., "MiText", "MiButton", "MiColumn"). |
| **ComponentConfig** | Bundle of config JSON, cubit, and widget args passed to builders. |
| **Conditional** | Expression (condition map) evaluated at runtime; branches to true/false value. |
| **Cubit** | Page-level state manager extending Bloc Cubit; orchestrates actions and state. |
| **Data** | Runtime map in MiState; holds user input, API response, computed values. |
| **Dispatch** | Process of routing action type to appropriate MiAction subclass and running `execute()`. |
| **DoNothingException** | Exception thrown to silently halt (no UI feedback). |
| **ErrorHandling** | Map of status codes → actions in ApiCallAction; branch on error. |
| **Factory** | Component registry (MiFactory) that builds widgets by name. |
| **FormKey** | GlobalKey<FormState> managed by cubit for form validation. |
| **MiCubit** | Abstract base class for page cubits; manages state, actions, repositories. |
| **MiException** | Base exception class; code, message, optional data. |
| **MiFactory** | Singleton registry of component builders; resolves component names to widgets. |
| **MiProcessor** | Optional abstract transformer for data before passing to factory. |
| **MiState** | Immutable state snapshot (data, config, status). |
| **MiText** | Text widget with theme styling; common component. |
| **PageArgs** | Constructor arguments passed to a page cubit. |
| **PageState** | Enum tracking lifecycle (loading, error, success, silent variants). |
| **Processor** | MiProcessor subclass that transforms data. |
| **Repository** | Data access layer abstraction (API, storage, auth, theme, etc.). |
| **SnackbarException** | Exception thrown to display non-blocking error toast. |
| **State** | Current page state (MiState); immutable, emitted by cubit. |
| **StateVariable** | Generic wrapper pairing name with value for widget internal state. |
| **Template string** | `${key}` in JSON resolved to state value at runtime. |
| **TextFieldController** | TextEditingController managed by cubit for text input binding. |
| **UIConfig** | JSON blueprint describing page layout and actions. |
| **ValidationException** | Exception thrown when form validation fails. |
| **WidgetArgs** | Context from parent (loop index, parent data) passed down tree. |
| **WidgetBuilder** | Function that builds a widget from ComponentConfig. |

← Back to [Functional guide](README.md)
