# Base Classes & Button Components

JSON-driven UI components built on a unified base contract. All components extend either `MiStatelessWidget` (new, recommended) or `MiStatefulWidget` (for stateful logic). Builders implement `IMiWidgetBuilder` and register with the factory via component key; the factory's `resolve()` method dispatches JSON config to the matching builder, which instantiates the component.

## Menus

### MiButtonMenu

Popup menu button — an icon/text trigger that opens a `PopupMenuButton` with a list of action tiles.

**Location:** `lib/src/core/uiComponents/MiButtonMenu/MiButtonMenu.dart`

**JSON key:** `"component": "buttonMenu"`

- `buttonTiles` — list of `{label, icon, action}` maps rendered as menu items
- `child` — optional custom trigger widget; falls back to an icon+text row (`icon`, `text`, `iconColor`, `textColor`, `textSize`)
- Selecting a tile invokes `cubit.invokeAction()` with that tile's `action`/`actionName`
- **Gotcha:** has a large commented-out legacy `buildWidget` override left in the source — dead code, ignore it

## Base Classes

### IMiWidget

Abstract interface defining core shape properties (padding, margin, alignment, color, width, height).

**Location:** `lib/src/core/uiComponents/IMiWidget.dart`

- No implementation; defines contract all components can expose
- Used for type checking and documentation

### IMiWidgetBuilder

Abstract builder interface for creating widgets from JSON config.

**Location:** `lib/src/core/uiComponents/IMiWidgetBuilder.dart`

- `build(component, factory, cubit, widgetArgs)` — factory method for widget construction
- `static applyDefault(item, componentName, defaults)` — merge defaults into a component config map (auto-wraps string items)
- All builders implement this interface and register with `MiFactory`

### MiStatelessWidget

Base class for stateless, reactive components (new standard).

**Location:** `lib/src/core/uiComponents/MiStatelessWidget.dart`

- Holds `ComponentConfig` (cubit, widgetArgs, config map)
- Provides `resolveParam()`, `resolveColor()`, `resolve()` helpers to extract and transform config values
- Streams cubit state changes (unless `listenToStateChanges: false`)
- Calls `buildWidget()` override within padding/margin/alignment wrapper
- **Key methods:** `resolveParam<T, E>(param)` — resolve typed config value; `buildComponent(config)` — build nested components

### MiStatelessWidgetDeprecated

Old-style stateless base (to be removed by end of February 2025).

**Location:** `lib/src/core/uiComponents/MiStatelessWidgetDeprecated.dart`

- Directly takes cubit, widgetArgs, and per-param `ParamDeprecated` instances (verbose)
- Use `MiStatelessWidget` instead
- **Gotcha:** deprecation notice in code; components still using it will break on removal

### MiStatefulWidget & MiWidgetState

Base classes for stateful components with lifecycle.

**Location:** `lib/src/core/uiComponents/MiStatefulWidget.dart`

- `MiStatefulWidget` — StatefulWidget subclass; holds `ComponentConfig`
- `MiWidgetState<W extends MiStatefulWidget>` — State subclass with same helpers as `MiStatelessWidget` (resolve, buildComponent, etc.)
- Use for components needing `initState()` or other lifecycle hooks
- **Example:** `ExampleStatefulWidget` in file shows pattern (define widget + state subclass)

### MiStatefulWidgetOld

Old stateful base extending `MiStatelessWidgetDeprecated`.

**Location:** `lib/src/core/uiComponents/MiStatefulWidgetOld.dart`

- Manages per-widget state via `StateVariable<T>` list (get/update helpers)
- Requires `initWidget()` and `initState()` overrides; auto-calls on first build
- **Gotcha:** verbose, deprecated approach; use `MiStatefulWidget` instead

## Buttons

### MiButton

Primary button component; supports multiple visual styles and states.

**Location:** `lib/src/core/uiComponents/MiButton/MiButton.dart`

**JSON component key:** `"button"`

- `label` — text (string or Text component config); `icon` — icon (string or Icon config)
- `type` — "filled" (default), "outlined", "text", "elevated", "tonal"
- `large: true/false` — affects padding, text size (16 vs 15), icon size
- `enabled: true/false` — disables onTap, changes colors (outlineVariant on disabled)
- `actionName` — action to invoke on tap; fires only if enabled
- `locked`, `lockedAction` — lock-don't-hide option; a locked button is faded, its icon is replaced by the lock icon, and a tap runs `lockedAction` instead of `actionName` (even when `enabled` is false); see [Locked components](../../json-authoring-guide.md#locked-components)
- `borderRadius`, `borderColor`, `onSurfaceColor` — customization
- **Gotcha:** type affects styling significantly (color, border, background)

### MiMicButton

Stateful recording button with waveform overlay and multipart upload.

**Location:** `lib/src/core/uiComponents/MiButton/MiMicButton/MiMicButton.dart`

**JSON component key:** `"miMicButton"`

- `showOverlay: true/false` — display recording waveform
- `base64ReturnKey` — state key to store base64-encoded audio
- `signedUrlApi`, `meetingStartApi`, `meetingGetPartUrlApi`, `meetingCompleteApi` — AWS S3 multipart upload config
- `buttonSize`, `iconSize` — dimensions
- `showMicButtonApiLoader: true/false` — show loading during upload
- **Gotcha:** requires microphone permission; API config must include path, data, response keys

### MiQuantityButton (Deprecated)

Quick add/remove quantity control.

**Location:** `lib/src/core/uiComponents/MiButton/MiQuantityButton/MiQuantityButton.dart`

- `quantityKey` — state key holding current quantity (int)
- `onIncrement`, `onDecrement` — actions to trigger on +/- tap
- Shows "Add" button when quantity ≤ 0; shows -, count, + row otherwise
- **Gotcha:** uses deprecated `MiStatelessWidgetDeprecated`; consider MiButton with custom logic

### MiSliderButton (Deprecated)

Swipeable activation button.

**Location:** `lib/src/core/uiComponents/MiButton/MiSliderButton/MiSliderButton.dart`

- `action`, `label`, `icon` — slide action, text, icon config
- `backgroundColor`, `buttonColor`, `labelStyle` — theming
- `vibrationFlag`, `dismissible`, `shimmer` — UX options
- **Gotcha:** uses deprecated base and `slider_button` plugin; maintenance at risk

### MiBackButton

Navigation button that pops the current route (builder shortcut).

**Location:** `lib/src/core/uiComponents/MiButton/MiBackButton/MiBackButtonBuilder.dart`

**JSON component key:** `"backButton"`

- No params; creates a text-type button with arrow-back icon and pop action
- Renders as `button` component internally
- Simple wrapper for navigation

### MiShareButton

Share action button (builder shortcut).

**Location:** `lib/src/core/uiComponents/MiButton/MiShareButton/MiShareButtonBuilder.dart`

**JSON component key:** `"shareButton"`

- No params; creates a text-type button with share icon and pop action
- Renders as `button` component internally

### MiDrawerButton

Responsive drawer toggle (shows only on mobile/compact layouts).

**Location:** `lib/src/core/uiComponents/MiButton/MiDrawerButton/MiDrawerButtonBuilder.dart`

**JSON component key:** `"drawerMenuButton"`

- No params; hides on tablet/desktop (uses `ResponsiveBuilder.getLayoutType()`)
- Renders as text-type button with menu icon and `openDrawer` action on compact
- **Gotcha:** returns `SizedBox.shrink()` on non-compact; layout-aware

### MiAudioRecorder

Stateful audio recording component with meeting API integration.

**Location:** `lib/src/core/uiComponents/MiButton/MiAudioRecorder/MiAudioRecorder.dart`

**JSON component key:** `"miAudioRecorder"`

- `icon`, `iconColor`, `backgroundColor` — button styling
- `meetingStartApi`, `meetingGetPartUrlApi`, `meetingCompleteApi` — multipart upload (meeting-specific)
- `stopButton`, `saveButton` — nested component configs (built widgets)
- `buttonSize`, `iconSize`, `borderColor` — dimensions
- **Gotcha:** complex state management; requires all three API endpoints for upload to work

## Chips & Selection

### MiChip

Compact selection/tag component.

**Location:** `lib/src/core/uiComponents/MiChip/MiChip.dart`

**JSON component key:** `"chip"`

- `label`, `icon` — chip text and icon (both optional)
- `type` — "filled" (colored bg, black text) or "outlined" (transparent bg, colored border); "text" (no outline)
- `large: true/false` — affects padding and text size (16 vs 15)
- `actionName` — action on tap
- `borderRadius`, `borderColor` — customization
- Padding auto-adjusts based on label/icon presence and type
- **Gotcha:** type="text" has thinner padding and different icon size

### MiCheckbox

Checkbox with optional label.

**Location:** `lib/src/core/uiComponents/MiCheckbox/MiCheckbox.dart`

**JSON component key:** `"checkbox"`

- `value` — boolean state key (auto-initializes to false)
- `label` — optional text label (tappable to toggle)
- `action` or `actionName` — action to fire on change
- `checkboxWidth`, `checkboxHeight` — box dimensions (default 24x24)
- `checkboxColor` — active color (default "primary")
- `borderRadius` — corner radius (default 6.0)
- Taps on label or checkbox toggle value; both trigger action
- **Gotcha:** auto-updates state data at `value` key on change (when key detected)
