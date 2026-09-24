# What is the component library?

← [Functional guide](README.md)

mEye's component library is a **JSON-to-Flutter widget dispatcher** — a catalog of 100+ pre-built UI widgets (buttons, cards, lists, forms, charts, etc.) that apps define declaratively in JSON and render without writing Dart code.

## The pattern: type → widget

Every component in a JSON page config has a `"component"` field that names its type. The **MiFactory** (the dispatcher) looks up that type and instantiates the matching Flutter widget:

```json
{
  "component": "button",
  "label": "Tap me",
  "actionName": "handleTap"
}
```

This becomes a `MiButton` widget on screen.

## Why JSON?

**Page composition becomes data.** 
- No Dart coding for UI layout
- Pages are portable (send between apps, version in databases)
- Dynamic pages respond to runtime state without recompilation
- Reduces Flutter app build times for UI-heavy features

## How it connects to Dart

Each component type (e.g., `"button"`, `"text"`, `"column"`) maps to a **builder function** registered in `MiFactory._coreNewBuilders`. The builder receives a `ComponentConfig` (JSON, cubit context, app state), resolves prop bindings (e.g., `${user.name}`), and returns a Flutter widget.

**Example flow:**
1. Page JSON says `{ "component": "button", "label": "${actionLabel}" }`
2. `MiFactory.build()` finds `MiButton.builder` in the registry
3. Builder calls `resolveParam(label)`, which:
   - Extracts `"${actionLabel}"` from JSON
   - Looks up `actionLabel` in cubit state
   - Substitutes the runtime value
4. Returns `MiButton` widget with resolved props
5. Flutter renders the button

## Component categories

The library organizes 100+ components into five groups (see [base-and-buttons.md](../base-and-buttons.md) etc. for complete catalogs):

- **Base & Buttons** — MiButton, MiChip, MiButtonMenu, MiBackButton, etc.
- **Cards & Containers** — MiLargeCard, MiSmallCard, MiGroupCard, MiBottomCard, etc.
- **Inputs & Pickers** — MiTextFormField, MiDropdown, MiDatePicker, MiCheckbox, MiRadio, etc.
- **Layout & Navigation** — MiColumn, MiRow, MiPage, PageLayout variants, MiTabs, MiSection, etc.
- **Media, Data & Misc** — MiNetworkImage, MiImageCarousel, MiLineChart, MiTable, MiText, MiIcon, etc.

## Next: Concepts

Read [Concepts](concepts.md) to understand how components are registered, how props bind to state, and how custom actions fire.
