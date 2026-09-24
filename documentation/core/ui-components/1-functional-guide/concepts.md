# Concepts

← [Functional guide](README.md)

## Component registration

Every UI widget in mEye must be **registered with MiFactory** before it can be built from JSON.

**Old way (deprecated):** Implement `IMiWidgetBuilder` interface, add to `_coreBuilders` map.  
**New way:** Define a static `builder` function on your widget class, add to `_coreNewBuilders` map.

When MiFactory sees `{ "component": "myButton" }` in JSON, it looks up `"myButton"` in its registry and calls the matching builder function with the JSON config (wrapped in `ComponentConfig`).

**Registration example (modern):**
```dart
class MiButton extends MiStatelessWidget {
  static const String componentName = 'button';
  
  // Called by MiFactory with JSON config
  const MiButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);
}

// In MiFactory._coreNewBuilders:
MiButton.componentName: MiButton.builder,
```

## Prop binding with ${}

Components accept props (configuration values) from JSON. Props can be **static values** or **bindings** that resolve to runtime state.

**Static props:**
```json
{ "label": "Click me", "enabled": true }
```

**Dynamic props (data binding):**
```json
{ "label": "${user.name}", "enabled": "${isFormValid}" }
```

When a prop value starts with `${`, the **WidgetHelper.resolve()** method:
1. Extracts the key path inside `${}` (e.g., `user.name` from `${user.name}`)
2. Looks up that path in `cubit.state.data` (the app's current state)
3. Substitutes the resolved value into the prop

**Supported key paths:**
- Simple: `${name}` → looks up `data['name']`
- Nested: `${user.email}` → looks up `data['user']['email']`
- Array index: `${items[0]}` → looks up `data['items'][0]`
- Global state: `${global.settings.theme}` → looks up app-level global data
- Storage: `${storage.userToken}` → reads from device storage
- Context: `${root}` → entire page state

## Building nested components

Any prop that is itself a component (e.g., `label` on MiButton can be a string **or** a custom Text component) uses `IMiWidgetBuilder.applyDefault()` to:
1. Accept a **string value** and auto-wrap it in a component config with sensible defaults
2. Accept a **component config object** and merge in theme/override defaults

**Example:**
```json
{
  "component": "button",
  "label": "My text"  // or { "component": "text", "text": "My text", ... }
}
```

The builder converts the string to `{ "component": "text", "text": "My text", "size": 16, ... }` and builds it as a nested widget.

## Actions and state mutations

When a user taps a button or changes form input, the component fires an **action**. Each action name maps to a handler in the app (usually via a `MiCubit` method).

```json
{
  "component": "button",
  "actionName": "submitForm"
}
```

On tap, `cubit.invokeAction(action: 'submitForm', widgetArgs: {...})` runs the handler. The cubit updates `state.data` (triggering re-renders of all listening components) or calls an API.

## Stateless vs. stateful

**MiStatelessWidget** — most components. Holds no internal state; reactively listens to cubit state changes via `StreamBuilder` and rebuilds when state emits.

**MiStatefulWidget** — for components needing lifecycle (e.g., audio recording, date picker with initialization). Extends Flutter's `StatefulWidget` and pairs with a `MiWidgetState<W>` class that has `initState()` hooks.

Both extend the same prop-resolution and builder mechanisms.

## Next: Glossary

[Glossary](glossary.md) defines key terms (MiCubit, ComponentConfig, MiFactory, etc.).
