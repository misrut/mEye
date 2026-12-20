# lib/src/core — Core Infrastructure

Load when: editing lib/src/core — cubit/state base classes, generic actions, repositories, helpers/utils, uiComponents design system, or exceptions.

## Conventions

Derived from the JSON-driven dispatch architecture (see documentation/architecture.md for full flow):

### Actions
- **File location:** lib/src/core/actions/*.dart
- **Base class:** extends `MiAction` (abstract; implement `execute(cubit, widgetArgs, action, data)`)
- **Dispatch key:** static const String `actionType = 'name'` (lowercase, camelCase or snake_case; examples: 'navigate', 'updateData', 'apiCall')
- **Registration:** added to `MiCubit.defaultActionProcessors` map (key=actionType, value=instance)
- **Value resolution:** actions use `resolve()` helper (inherited from MiAction) to extract/transform config values from JSON, cubit state, widgetArgs, or context
- **Naming:** PascalCase class name ending in "Action" (e.g., `NavigationAction`, `UpdateDataAction`, `ApiCallAction`)
- **Gotcha:** actions are resolved recursively (condition eval, list sequencing, string lookup in ui.config.actions) before execution; subclasses should implement `invokeCustomAction()` for page-specific logic
- See: lib/src/core/actions/NavigationAction.dart, lib/src/core/actions/UpdateDataAction.dart (3–40 lines each for patterns)

### UI Components (design system)
- **File location:** lib/src/core/uiComponents/ComponentName/ (one subfolder per component, contains component.dart + optional builder file)
- **Base class:** extends `MiStatelessWidget` or `MiStatefulWidget` (which extend Flutter Widget)
- **Component key:** static const String `componentName = 'camelCase'` (examples: 'bottomSheet', 'cardWithBgPageLayout', 'orderCard', 'mapPageLayout'); the value must match the JSON `componentName` byte-for-byte (keys are NOT kebab-case)
- **Registration:** added to `MiFactory._coreBuilders` or `_coreNewBuilders` map (key=componentName, value=builder instance/static method)
- **Builder signature:** either implement `IMiWidgetBuilder.build()` (old pattern, now deprecated) or provide static `builder(ComponentConfig config)` method returning Widget (new pattern)
- **Config schema:** components declare params as `final Param<T, E>` fields (type-safe; T=return type, E=JSON input type, includes defaultValue/helper transform function)
- **Naming:** PascalCase class name starting with "Mi" (e.g., `MiText`, `MiButton`, `MiGroupCard`)
- **Gotcha:** 100+ components live here (largest subsystem); organize new additions by category (base, buttons, cards, layout, input, media, data) to match documentation/core/ui-components/
- See: lib/src/core/uiComponents/MiText/MiText.dart (param declarations at top), lib/src/core/uiComponents/MiButton/MiButton.dart (complex example with subvariants)

### State & Data Models
- **MiCubit:** abstract base class in lib/src/core/cubit/MiCubit.dart; subclass per page to override `getAdditionalActionProcessors()`, `getAdditionalBuilders()`, `invokeCustomAction()`
- **MiState:** immutable state container (data, uiConfig, ui widget, pageState enum, etc.); use `copyWith()` for updates
- **Param pattern:** lib/src/core/models/Param.dart for type-safe widget config (replaces deprecated ParamDeprecated)
- **Gotcha:** `updates` counter increments on every state change to force rebuilds; `widgetArgs` scoped per list item or nested context (can shadow root data keys)

### Helpers & Utilities
- **Location:** lib/src/core/helpers/ and lib/src/core/utils/
- **Pattern:** static methods or factory constructors; transform JSON values to Flutter types (e.g., AlignmentHelper, ColorHelper, DataUtil, NetworkImageUtil)
- **Naming:** PascalCase ending in "Helper" or "Util" (e.g., `DoubleHelper.get()`, `ColorHelper.get()`, `DataUtil.getValue()`)

### Repositories
- **Location:** lib/src/core/repositories/
- **Pattern:** abstract interface (I*Repository) + concrete implementation; injected via BuildContext.read<>() into MiCubit
- **Core repos:** StorageRepository (encrypted storage), APIRepository (HTTP), AppRepository (app state), IUserRepository (user data), IMiReportingRepository (error reporting)
- **Gotcha:** feature-specific repos live in lib/src/features/*/repositories/ (e.g., IAuthRepository, ILocationRepository)

## Extension API

Domain code (app-specific components, actions, page layouts, cubits, chat types) lives outside mEye and plugs in through `MiExtension`.
- Full reference: **documentation/core/extension-api.md** (every field, the consumer of each field, `MiDataKeys`).
- Public entry point for extension packages: **lib/meye_extend.dart** (barrel of the extension symbols).
- Wiring: `AppRepository(extensions: [...])` installs them into `MiExtensionRegistry` once; `AppBloc(lifecycleHooks: ...)` takes `IAppLifecycleHook` implementations directly.
- Do not add domain code to mEye; mEye must never import the extension package.

## Reference Docs

Full detail and complete inventory:
- **documentation/architecture.md** — JSON-driven dispatch layer: MiFactory (widget registration), MiProcessor (config transform), MiAction (execution), MiCubit (orchestration)
- **documentation/core/INDEX.md** (hub)
  - **state-and-models.md** — MiCubit, MiState, PageState, ComponentConfig, Param (type-safe config)
  - **actions.md** — ~30 action types (navigation, data, API, forms, device access, timers, etc.); each lists actionType key, params, gotchas
  - **exceptions.md** — MiException hierarchy, error handling in MiCubit.handleError()
  - **repositories.md** — StorageRepository, APIRepository, AppRepository, user/reporting repos
  - **helpers-and-utils.md** — 24 utility files (AlignmentHelper, ColorHelper, DataUtil, etc.)
  - **ui-components/INDEX.md** — 100+ components organized by category (base, buttons, cards, layout, input, media, data)

Do NOT re-derive from source; open these for detail.

## Sync-set: When you add/change a component or action, update ALL of these

**CRITICAL: Keep these in lockstep or dispatch will fail and docs will be stale.**

### New Action: actionType 'foo' with class FooAction
1. **Create** lib/src/core/actions/FooAction.dart extending MiAction
   - `static const String actionType = 'foo'` (lowercase, camelCase preferred)
   - implement `execute(cubit, widgetArgs, action, data)` returning `Future<Map>`
2. **Register**
   - Generic mEye actions: add `FooAction.actionType: FooAction(),` to MiCubit.defaultActionProcessors (lib/src/core/cubit/MiCubit.dart, ~line 174–220; `const FooAction()` if immutable)
   - Domain (app-package) actions: do NOT add them to defaultActionProcessors; put them in `MiExtension.actions` and pass the extension to `AppRepository(extensions: [...])` (see Extension API below)
3. **Document** in documentation/core/actions.md
   - Add section with name, file path, actionType key, params/fields, gotchas (copy format from existing entries)
4. **(Optional) Export** in lib/meye.dart if the action is part of the public API
5. **(Optional, stale)** Docusaurus: consider adding to docs/docs/Actions/ if the component reference site is being maintained (currently stale relative to documentation/)

### New Component: componentName 'fooBar' with class MiFooBar
1. **Create** lib/src/core/uiComponents/MiFooBar/ folder
   - MiFooBar.dart: class MiFooBar extends MiStatelessWidget (or MiStatefulWidget)
   - `static const String componentName = 'fooBar'` (camelCase; must match the JSON key exactly)
   - Declare params as `final Param<OutputType, InputType> paramName = const Param('key', ...)` fields
   - Provide `const MiFooBar.builder(ComponentConfig componentConfig, {Key? key})` constructor
   - **(Optional)** MiFooBarBuilder.dart if using deprecated IMiWidgetBuilder pattern (being phased out)
2. **Register** in MiFactory (lib/src/core/MiFactory.dart, ~line 185–233)
   - Add to `_coreNewBuilders` map: `MiFooBar.componentName: MiFooBar.builder,` (new pattern)
   - OR `_coreBuilders` map: `MiFooBarBuilder.componentName: MiFooBarBuilder(),` (old pattern, deprecated)
3. **Document** in documentation/core/ui-components/INDEX.md or a category file (base-and-buttons.md, cards-and-containers.md, layout-and-navigation.md, inputs-and-pickers.md, media-data-misc.md)
   - Add row: `| [MiFooBar](./example.md) | Short description of widget and use case |`
   - Then create/update the referenced .md file with params, examples, gotchas (copy format from existing components like MiText, MiButton, MiGroupCard)
4. **(Optional) Export** in lib/meye.dart if the component is part of the public API
5. **(Optional, stale)** Docusaurus: consider adding to docs/docs/Components/ (currently stale; check if project is maintaining this)

### Updated Action or Component
- Re-check step 2–3 above if actionType/componentName or dispatch key changed
- Update all references in documentation if params/behavior changed
- If refactoring: search for action/component name in all docs to catch outdated examples

### Category Organization (ui-components)
- **base-and-buttons.md** — MiStatelessWidget, MiStatefulWidget (base classes); button variants (MiButton, MiBackButton, MiShareButton, MiDrawerButton, menu buttons)
- **cards-and-containers.md** — card layouts (MiLargeCard, MiSmallCard, MiGroupCard, MiBottomCard, MiContainer, MiDiscoveryCard, etc.)
- **layout-and-navigation.md** — page layouts, columns/rows, headers, navigation components (PageLayout, MiPage, MiColumn, MiRow, MiHeader, MiTabs, MiSection, MiSliverAppBar)
- **inputs-and-pickers.md** — form inputs, pickers (MiTextFormField, MiSearchField, MiDropdown, MiCheckbox, MiDatePicker, MiTimePicker, MiRadio, toggles)
- **media-data-misc.md** — media (MiNetworkImage, MiImageCarousel), data (MiTable, MiLineChart, MiTableCalendar), utilities (MiTabs, MiText, MiIcon, webview, tooltip, listener)
