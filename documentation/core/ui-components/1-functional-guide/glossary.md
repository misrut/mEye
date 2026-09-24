# Glossary

← [Functional guide](README.md)

**Component**
A UI widget type (e.g., `"button"`, `"text"`, `"column"`) defined in JSON. The `"component"` field names which type to instantiate.

**ComponentConfig**
A Dart data class holding (1) the JSON config map, (2) the MiCubit instance for state access, (3) widgetArgs (scoped variables passed down from parent components). Builders receive this as their sole argument.

**Data binding**
A prop value starting with `${}` that resolves to runtime state. E.g., `"label": "${user.name}"` looks up `user.name` in cubit state.

**IMiWidgetBuilder** (deprecated)
Old interface for component builders; still used by ~20 older components. Implement `build()` and register in `MiFactory._coreBuilders`.

**MiButton, MiText, MiColumn, etc.**
Concrete Flutter widget classes extending `MiStatelessWidget` or `MiStatefulWidget`. Each holds a `ComponentConfig`, defines `Param` fields for its props, and implements `buildWidget()` to render itself.

**MiCubit**
The app's state management object (extends Bloc). Holds `state.data` (the entire app state), theme repository, factory, and methods like `invokeAction()` to handle user interactions.

**MiFactory**
The component dispatcher. Holds registries of builder functions (`_coreNewBuilders`, `_coreBuilders`). When given a component type, looks it up and calls its builder.

**MiStatelessWidget**
Base class for reactive, stateless components. Exposes helpers (`resolveParam()`, `buildComponent()`, etc.) for prop resolution and nested widget building. Automatically wraps itself in `StreamBuilder` to listen for cubit state changes.

**MiStatefulWidget & MiWidgetState**
Base classes for stateful components (those needing `initState()`, `dispose()`, or internal lifecycle). Pair analogously to Flutter's `StatefulWidget` and `State`.

**Param**
A typed prop descriptor. Each component defines `Param` fields (e.g., `final Param<Color, String> borderColor`) that specify how a JSON prop key maps to a typed Dart value, with optional helpers for conversion (e.g., `DoubleHelper.get` to parse string numbers).

**WidgetArgs**
A map of scoped variables passed down from parent to child components. Used for loop indices, list item data, etc. Accessible to child props via `${...}` binding.

**WidgetHelper**
Utility class with methods to resolve props, build components, handle color/dimension parsing. Implements the core `resolve()` method that expands `${}` bindings.

**Theme repository**
Holds default colors, sizes, and component-specific style overrides. When a component prop is null, WidgetHelper falls back to theme defaults (e.g., `{ button: { type: "filled", size: 16 } }`).
