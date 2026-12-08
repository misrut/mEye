# Miscellaneous UI Features

Modular UI components and actions for bottom sheets, drawer navigation, progress forms, sliver app bars, and snackbars. These features integrate with MiFactory for dynamic widget building and support JSON-driven configuration.

## Bottom Sheets

Multi-type bottom sheet system using a plugin dispatch pattern via IMiBottomSheetBuilder. Types: Default, List, and SelectFromList, each registered as a builder component.

### ShowBottomSheet (Action)

Display a modal bottom sheet or side sheet (responsive to layout).

**Location:** `lib/src/features/bottomSheet/actions/ShowBottomSheet.dart`

**actionType key:** `"showBottomSheet"`

- `bottomSheet` — map config for the sheet content; resolved via `miFactory.build()`
- Uses `wolt_modal_sheet` for responsive display: bottom sheet on compact, side sheet on larger layouts
- Sheet wraps child in `SingleChildScrollView` with `ModalScrollController`

### IMiBottomSheetBuilder (Dispatcher)

Route `MiBottomSheet` config to the correct sheet type builder based `bottomSheetType` key.

**Location:** `lib/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheetBuilder.dart`

**componentName key:** `"MiBottomSheet"`

- `typeKey` — `"bottomSheetType"`; matches against builder `typeValue`
- Routes to: `listBottomSheet`, `defaultBottomSheet`, `selectFromListBottomSheet`
- Default: returns `SizedBox.shrink()` (silent fail if type unknown)
- **Gotcha:** requires `component['component']` reassignment before delegating to factory.resolve()

### MiDefaultBottomSheetBuilder

Basic bottom sheet wrapper for simple child content.

**Location:** `lib/src/features/bottomSheet/ui/DefaultBottomSheet.dart/MiDefaultBottomSheetBuilder.dart`

**componentName key:** `"defaultBottomSheet"`, **typeValue:** `"defaultBottomSheet"`

- `childComponent` — nested widget map to render inside sheet
- `form` — `true` wraps the content in a `Form` (`cubit.formKeySheet`) so the fields' `isRequired` / `validationRegex` run when a button calls `{"actionType": "validateForm", "target": "sheet"}` (a sheet is opened on top of the page, so it is not under the page's form). Default `false`: the sheet is unchanged.
- Standard layout params: color, width, padding, margin, alignment, height

### MiListBottomSheetBuilder

List-scrolling bottom sheet with optional search and empty state.

**Location:** `lib/src/features/bottomSheet/ui/MiListBottomSheet/MiListBottomSheetBuilder.dart`

**componentName key:** `"listBottomSheet"`, **typeValue:** `"listBottomSheet"`

- `listKey` — state key referencing the list to display
- `searchable: true/false` — add search field
- `childComponent` — template widget for each list item
- `emptyDisplayText` — message when list empty
- `layoutConfig` — layout variant (e.g., "grid", "list")
- `spacing` — gap between items

### MiSelectFromListBottomSheetBuilder

Multi-select picker bottom sheet with API integration and search.

**Location:** `lib/src/features/bottomSheet/ui/MiSelectFromListBottomSheet/MiSelectFromListBottomSheetBuilder.dart`

**componentName key:** `"selectFromListBottomSheet"`, **typeValue:** `"selectFromListBottomSheet"`

- `pageItemsApi` — API call config to fetch available items
- `pageItemsId`, `pageItemsQuantity` — map keys for item ID and quantity fields
- `pageItemCardLine1/Line2` — display labels for list items
- `pageSearchProps` — fields to search against (array)
- `selectedItems` — pre-selected items
- `pageSaveApi` — API call on confirm/save
- `pagePopAction` — action to run on close
- `isRequired: true/false` — validation gate
- `button` — custom submit button widget

## Drawer & Navigation Sidebar

Drawer and sidebar UI components for primary navigation, with pluggable content (tiles, buttons, footer). DrawerRepository manages registration and permanent vs. modal display.

### DrawerRepository

Manage drawer/sidebar widget and config registration, decide permanent vs. modal mode.

**Location:** `lib/src/features/drawer/DrawerRepository.dart`

- `init({drawerWidget, drawerConfig})` — register custom widget or JSON config
- `getDrawer(cubit, permanent: false)` — build drawer; if permanent, sets config flag
- `usePermanentSidebar(layout)` — static: true for non-compact layouts
- `clear()` — unregister drawer
- **Gotcha:** `getDrawer()` makes a deep JSON copy of config before building to avoid mutation

### MiDrawer

Modal/permanent drawer component with header, tiles, buttons, and footer sections.

**Location:** `lib/src/features/drawer/MiDrawer.dart`

**componentName key:** `"drawer"`

- `imageUrl` — profile/header image
- `title`, `subtitle` — header text
- `tiles` — list of navigation items; each can be a custom widget or map (auto-resolves `routeUrl` with highlight on current route)
- `buttons` — header action buttons (built via `miFactory`)
- `bottomTile`, `bottomTile2` — footer navigation items; bottomTile2 accepts inline `action` map or routes
- `footer` — custom footer widget
- `highlightColor` — accent for active tile (default: secondaryContainer)
- Tile keys `locked` / `lockedAction` — a locked tile is faded with a lock icon at its right end; tapping it runs `lockedAction` (after closing the drawer) instead of navigating; see [Locked components](../json-authoring-guide.md#locked-components)
- `permanent: true/false` — show close button on non-permanent, skip drawer.close() on permanent
- **Gotcha:** tile highlight auto-detected from `GoRouterState.matchedLocation`; routeUrl is matched as-is, case-sensitive

### MiSidebar

Persistent sidebar (desktop) variant: narrower than drawer, always visible, similar tile/button structure.

**Location:** `lib/src/features/drawer/MiSidebar.dart`

**componentName key:** `"sidebar"`

- `imageUrl`, `title`, `tiles`, `buttons`, `bottomTile`, `footer` — same as MiDrawer
- Width: fixed 260px (vs. drawer's 310px)
- No close button; always calls `drawer.close()` on tile tap (app-level close logic)
- Tile keys `locked` / `lockedAction` behave as on MiDrawer: a locked tile runs `lockedAction` instead of navigating
- **Gotcha:** no `permanent` param; assumes always-visible (MiSidebar doesn't support toggle)

## Navigation & Routing

Base router class extended by host apps to define custom routes, auth flows, and page wrapping.

### MiRouter (Base Class)

Abstract router pattern for host apps to subclass and override core hooks.

**Location:** `lib/src/features/navigation/router/MiRouter.dart`

- **initialRoute** — getter: starting route (default: "/home"); override to customize
- **authRedirect(context, appState, routerState, pageConfig)** — gate access based on auth status; return redirect path or null to allow
  - Returns "/login" if unauthenticated and page requires auth (`requireAuth != false` in page config)
  - Redirects authenticated users away from "/login" back to "/home"
- **extraRoutes** — getter: list of GoRoute to add to shell (override to inject custom pages)
- **routeInit(context, state, child)** — hook called on route change before UI builds (e.g., init analytics)
- **wrapperBuilder(context, state, child)** — wrap each route in custom provider/bloc layers (e.g., theme, locale)
- **router** (property) — returns configured GoRouter instance
- Internal: uses GoRouter with ShellRoute; auto-injects MiAppWrapper and MiAuthWrapper; supports 4-level catch-all routes (`/:route1/:route2/:route3/:route4` → DefaultPage with path params merged into pageArgs)
- **Gotcha:** authRedirect checked *before* page render; null means allow; return path redirects silently; extraRoutes must prepend to routes list for priority

## Progress Form

Multi-step form widget for sequential form sections with progress indication.

### MiProgressFormBuilder

Builder for multi-step form component.

**Location:** `lib/src/features/progressForm/ui/MiProgressForm/MiProgressFormBuilder.dart`

**componentName key:** `"progressForm"`

- `mainTitle`, `mainSubTitle` — form header text
- `mainHeading` — custom heading widget
- `sections` — list of step/section maps (e.g., `[{title, fields: [...]}, ...]`)
- Standard layout params: color, width, height, padding, margin, alignment
- **Gotcha:** no built-in validation; validate via action chain (e.g., validateForm action per section)

## Sliver App Bar

Sliver-based scrollable app bar with expandable content, pinned actions, and tab bar.

### MiSliverAppBarBuilder

Builder for sliver app bar component with collapsible header and tabs.

**Location:** `lib/src/features/slivers/MiSliverAppBar/MiSliverAppBarBuilder.dart`

**componentName key:** `"sliverAppBar"`

- `title` — collapsible header text (or dynamic value from state)
- `backButtonRoute` — route for back button (push vs. go)
- `onTapAction` — action fired on header tap (e.g., "profileTapAction")
- `expandedComponent`, `pinnedComponent` — widgets for expanded/pinned sections
- `trailingButtons` — list of action button widgets (e.g., IconButton for menu)
- `tabBarButtons` — list of tab labels/config (if nested in TabBar)
- Standard layout params: color, width, height, padding, margin, alignment
- **Gotcha:** uses `SliverAppBar` internally; expansion ratio/snap/float behavior not exposed in builder params (see MiSliverAppBar.dart for hardcoded values)

## Snackbars & Toasts

Action-based snackbar system with stream-driven updates and error listeners.

### ShowSnackbarAction (Action)

Display a styled snackbar with optional action button.

**Location:** `lib/src/features/snackbar/actions/ShowSnackbar.dart`

**actionType key:** `"showSnackbar"`

- `message` — snackbar text (resolved from action/data/widgetArgs)
- `duration` — milliseconds (default: 4000)
- `backgroundColor`, `textColor` — resolved via theme helper (e.g., "white", "black")
- `fontSize` — text size (default: 16)
- `actionButton` — optional map with:
  - `label` — button text (default: "OK")
  - `textColor` — button text color
  - `action` — action to invoke on button press
- Side effect: clears previous snackbars before showing new one
- **Gotcha:** floating behavior + rounded corners; color resolution fails silently (defaults to white/black if not found)

### ThrowSnackBarError (Action)

Throw a SnackbarException to be caught by error handlers.

**Location:** `lib/src/features/snackbar/actions/ThrowSnackBarError.dart`

**actionType key:** `"throwSnackBarError"`

- `message` — error message (required to throw)
- `errorCode` — identifier (default: "UI-002")
- `data` — optional context object attached to exception
- **Gotcha:** silently does nothing if message is null; exception type is `SnackbarException`, not generic Exception

### SnackbarRepository

Stream-based snackbar state management.

**Location:** `lib/src/features/snackbar/repositories/SnackbarRepository.dart`

- `snackbarStream` — broadcast stream of snackbar configs (map or null)
- `snackbar` getter — current snackbar state
- `showSnackbar({required Map snackbar})` — emit snackbar to stream
- `removeSnackbar()` — emit null (dismiss)
- `init()` — initialize stream (emit null on startup)

### SnackbarListener

Stream listener widget that watches SnackbarRepository and shows snackbars via MiSnackBar.

**Location:** `lib/src/features/snackbar/ui/SnackbarListener.dart`

- Wraps child with StreamBuilder on `snackbarRepository.snackbarStream`
- On new snackbar config in stream, calls `MiSnackBar.showErrorSnackBar(cubit, message)`
- Non-blocking: queues via addPostFrameCallback
- **Gotcha:** only handles display; showSnackbar action is the primary user-facing API; SnackbarListener used for app-level error notifications

### MiSnackBar

UI component for displaying snackbars.

**Location:** `lib/src/features/snackbar/ui/MiSnackBar.dart`

- `showErrorSnackBar(cubit, message)` — static method to show error snackbar
- Integrates with Scaffold to display
