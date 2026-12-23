# UI Components: Layout & Navigation

JSON-driven layout and navigation widgets that compose pages, arrange children responsively, and manage map-based views. Most extend `MiStatelessWidget` and accept ComponentConfig for factory-based instantiation. Use within `MiPage` or as part of page layout hierarchies.

## MiPage

Wraps a cubit in BlocProvider and renders its UI; handles page initialization and notification routing.

**Location:** `lib/src/core/uiComponents/MiPage/MiPage.dart`

- Generic over cubit type `<T extends MiCubit<E>>` and state type `E`
- Constructor: `MiPage(cubit, pageArgs)` — BlocProvider wraps the cubit
- On init: calls `getPageDataFromAPI(pageArgs)` and subscribes to notifications
- If notification has `metaData['ROUTE']`, pushes that route via GoRouter
- Renders `state.ui` in Scaffold body; **SizedBox.shrink()** on null UI
- **Gotcha:** page args passed to cubit's API fetch; notification routing bypasses return values

## PageLayout

Abstract base for all page layout types; provides loading states, popups, and responsive wrapper logic.

**Location:** `lib/src/core/uiComponents/PageLayout/PageLayout.dart`

- **JSON key:** `"pageLayout": "..."` (switches to specific layout type)
- Factory pattern: routes to DefaultPageLayout, CardWithBgPageLayout, MapPageLayout, ChatPageLayout, OrderingPageLayout, etc.
- Key methods: `buildPageLayout()` (abstract), `pageStateHandler()`, `stateListener()`, `responsiveWrapper()`
- Breakpoints at 600, 720, 840, 960, 1080, 1200, 1400, 1600px for body width clamping
- Handles PageState.loading (shows Loading widget), PageState.error, PageState.silentLoading (popup), silentError (snack bar)
- BlocConsumer on cubit; Stack layers: background container, form, popups, overlays
- **Gotcha:** uses `visualBreakpoints` to constrain page width; override `getPageBodyWidth()` for custom behavior

## DefaultPageLayout

Standard full-width page layout (most common); renders child UI directly.

**Location:** `lib/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart`

- **JSON key:** `"pageLayout": "default"` (typeValue: "default")
- Extends PageLayout; `buildPageLayout()` renders child UI from componentConfig
- No special structure; relays state to child components
- Use for simple pages with standard Scaffold + SafeArea + Form wrapping

## MapPageLayout

Page layout with responsive Google Maps; splits view between map and sidebar on larger screens.

**Location:** `lib/src/core/uiComponents/MapPageLayout/MapPageLayout.dart`

- **JSON key:** `"pageLayout": "map"` (typeValue: "map")
- Params: `bottomSheet`, `sideSheet`, `headerLeadingButton`, `onMapCreated` (action list), `orderData` (map)
- Cubit: MapCubit with map-specific actions registered (SetMarkers, SetRoute, FocusOnMarker, FocusOnRoute)
- Layout modes (ResponsiveBuilder):
  - **extraLarge/large/expanded:** 75% map (left) + 25% sidebar (right)
  - **medium:** 70% map + 30% sidebar
  - **compact:** full-screen map with bottom sheet overlay
- Markers/polylines rendered from state data keys `_MARKERS`, `_ROUTE`
- Overlay card shown if location data missing (DELIVERY_BOY_LAT, etc.) or permanent delivery
- **Gotcha:** GoogleMap initialCameraPosition hardcoded to Mumbai (19.0760, 72.8777); markers use BitmapDescriptor.defaultMarkerWithHue for color

### MapPageLayout Actions

MapCubit registers map-specific action processors:

**SetMarkers** — `"setMarkers"`
- Sets state `_MARKERS` list; each marker has `lat`, `long`, `name`, `info`, `hue` (marker color)
- Markers rendered on Google Map with red default hue

**SetRoute** — `"setRoute"`
- Sets state `_ROUTE` with `route` array of [lat, long] waypoints
- Polyline drawn in dark accent color with round joints and end caps

**FocusOnMarker** — `"focusOnMarker"`
- Animates map camera to marker at given lat/long

**FocusOnRoute** — `"focusOnRoute"`
- Animates map camera to fit entire polyline route (bounds calculation)

## ResponsiveBuilder

Utility for width-based responsive layouts; determines LayoutType and passes to builder callback.

**Location:** `lib/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart`

- Wraps LayoutBuilder; passes `LayoutType` enum (compact, medium, expanded, large, extraLarge)
- Breakpoints: compact <600px, medium <840px, expanded <1200px, large <1600px, extraLarge >=1600px
- Static `getCrossAxisCount(layoutConfig, layoutType)` parses layout config string:
  - `"max"` → 1 column everywhere
  - `"2-1"` → 2 cols (large), 1 col (compact/medium)
  - `"1-2-1-1-1"` → 5-element array per LayoutType (all 5 types)
- Builder receives (context, constraints, layoutType) to conditionally layout children

## MiColumn

Vertical layout that switches between Column (single-column config) and DynamicHeightGridView (multi-column).

**Location:** `lib/src/core/uiComponents/MiColumn/MiColumn.dart`

- **JSON key:** `"component": "column"`
- Params: `children` (list, required), `spacing` (default 20), `mainAxisAlignment`, `crossAxisAlignment`, `layoutConfig` (grid config string)
- On single column: vertical Column with spacing-based padding applied to all but last child
- On multi-column (layoutConfig parsed): DynamicHeightGridView with mainAxisSpacing, crossAxisSpacing
- Children map entries can have `flexible: true`, `expanded: true` (wraps in Flexible/Expanded)
- Applies constraints via `applyConstraint()` to ensure items fit column width evenly
- **Gotcha:** last child gets 0 padding (no trailing spacing); flexible/expanded flex defaults to 1
- **Known issue (crash):** `applyPadding()` wraps every child in a `Padding` *after* `resolveChildren()` has already wrapped `flexible`/`expanded` children in `Flexible`/`Expanded`. In the single-column path this produces `Column > Padding > Expanded`, which throws `Incorrect use of ParentDataWidget` ("Expanded(flex: 1) wants to apply ParentData of type FlexParentData ... BoxParentData") at runtime. Flexible/Expanded only work directly inside a `Row` or `Column`, and in a `Column` they add nothing for a full-width child.
  - **Config rule:** never set `"expanded": true` or `"flexible": true` on a child of a `"column"` component. Use it only on children of a `"row"`.
  - **Framework fix (not yet applied):** in `MiColumn.applyPadding`, skip the outer `Padding` for `Flexible`/`Expanded` children and push the bottom padding inside them instead (`Expanded(child: Padding(...))`).
  - **Seen in:** `merchant-app/lib/app_config/routes/manage-orders/page.json` ("En Route" status branch). Fixed by removing `"expanded": true` from that button, in both `merchant-app` and `merchant-app-web`.

## MiRow

Horizontal layout with optional Wrap; handles spacing and flexible children.

**Location:** `lib/src/core/uiComponents/MiRow/MiRow.dart`

- **JSON key:** `"component": "row"`
- Params: `children`, `mainAxisAlignment` (default "start"), `crossAxisAlignment` (default "center"), `spacing` (default 20), `runSpacing`, `wrap` (default false), `flexibleChildren` (default false)
- If `wrap: false`: Row with spacing-based right padding on all but last child; can use Flexible/Expanded on children
- If `wrap: true`: Wrap with alignment, crossAxisAlignment, spacing, runSpacing
- Children can be Widget or Map (built via miFactory); supports `flexible`, `expanded` flags with flex param
- **Gotcha:** wrap mode filters to widgets only (whereType<Widget>()); flexibleChildren overrides local flex on each child

## MiRowWithouWrap

DEPRECATED — currently commented out; was an older non-wrapping row variant.

**Location:** `lib/src/core/uiComponents/MiRowWithouWrap/MiRow.dart`

- Entire file is commented; do not use

## MiFlexible

Wraps child in Flutter's Flexible widget with flex factor.

**Location:** `lib/src/core/uiComponents/MiFlexible/MiFlexible.dart`

- **JSON key:** (via .internal constructor) N/A for JSON; used programmatically
- Params: `child` (Widget, required), `flex` (int, default 1)
- Simple wrapper: `Flexible(flex: resolveParam(flex), child: child)`
- **Gotcha:** throws if child null; child parameter is non-nullable

## MiPadding

Applies EdgeInsets padding around a child widget.

**Location:** `lib/src/core/uiComponents/MiPadding/MiPadding.dart`

- **JSON key:** (via .internal) N/A for JSON
- Params: `child` (Widget), `padding` (EdgeInsets list [top, right, bottom, left])
- Resolves `padding` from EdgeInsetsHelper; defaults to EdgeInsets.zero
- If child null, Padding still renders with null child (results in shrink)

## MiScrollableRow

Horizontally scrollable Row; extends MiRow and wraps result in SingleChildScrollView.

**Location:** `lib/src/core/uiComponents/MiScrollableRow/MiScrollableRow.dart`

- **JSON key:** `"component": "scrollableRow"`
- Inherits all MiRow params: `children`, `mainAxisAlignment`, `spacing`, etc.
- Internally sets `wrap: false` and ignores `runAxisAlignment`, `runSpacing`
- buildWidget calls `super.buildWidget()` (MiRow) then wraps in SingleChildScrollView(scrollDirection: Axis.horizontal)
- StreamBuilder on cubit stream for reactivity
- **Gotcha:** disables wrapping behavior; if you need wrap, use Wrap directly

## MiHorizontalListView

Renders a horizontal scrollable list of items from a state key.

**Location:** `lib/src/core/uiComponents/MiHorizontalListView/MiHorizontalListView.dart`

- **JSON key:** `"component": "horizontalListView"`
- Params: `listKey` (state key, string), `spacing` (default 20), `searchable` (bool), `childComponent` (map template), `spacerComponent` (optional divider), `emptyDisplayText` (default "No Data")
- Resolves list from state at listKey; if empty, shows emptyDisplayText
- Iterates list, builds each item with `childComponent` config + updated widgetArgs
- If `spacerComponent` provided, renders it between each pair of items
- If `searchable: true`, skips items where `match: false`
- **Gotcha:** spacerComponent not shown after last item; uses resolveParam to fetch list dynamically

## MiSection

Flexible section renderer supporting multiple section types: button, line, list, horizontalList, textMatrix, collapsible, iconAndText.

**Location:** `lib/src/core/uiComponents/MiSection/MiSection.dart`

- **JSON key:** `"component": "section"` (sectionType determines builder)
- Params: `sectionConfig` (map with sectionType and type-specific fields)
- **button:** line1/line2 (headers), image/imageSize, button action; displays in Row with image on left, text in middle, button on right
- **line:** renders single line (text or nested component)
- **list:** renders vertical list of items from listKey; line1/line2, rightText per item; title with titleSpacing; spacing between items
- **horizontalList:** horizontal wrappable list with maxItems fold/expand toggle; customizable foldedComponent or default "+N" badge
- **textMatrix:** renders array of text as evenly-spaced Row
- **collapsible:** expands/collapses sections based on pin flag; toggles "View Details" / "Hide Details" text
- **iconAndText:** icon + text with optional custom spacing (default 4px)
- Nested sections via recursion; applies defaults from IMiWidgetBuilder
- **Gotcha:** list/horizontalList create new widgetArgs for each item with updated path (e.g., `listKey.[0]`); collapsible persists collapse state in StatefulBuilder

## MiHeaderWithNavButtons

Header bar with tab buttons and trailing action buttons.

**Location:** `lib/src/core/uiComponents/MiHeaderWithNavButtons/MiHeaderWithNavButtons.dart`

- **JSON key:** `"component": "headerWithNavButtons"`
- Params: `tabBarButtons` (list of {label, icon, focus, action}), `trailingButtons` (list of widgets), height (default 100)
- Renders Row: Expanded left side for tab buttons, right side for trailing widgets
- Tab buttons: icon (top, 24px) + label (bottom, 14px bold); gold (#FFB74D) bg if focused, white + border otherwise
- Taps invoke action via cubit.invokeAction()
- LayoutBuilder for responsive width; fixed height
- **Gotcha:** focus state does not auto-toggle (no click handler for toggle, only action invocation); trailing buttons are pre-built Widgets

## MiDivider

Renders a solid or dotted divider line in horizontal or vertical direction.

**Location:** `lib/src/core/uiComponents/MiDivider/MiDivider.dart`

- **JSON key:** (via .internal) N/A for JSON
- Params: `direction` (Axis.horizontal default), `thickness` (default 1), `dotted` (bool), `dashLength` (default 4), `dashGapLength` (default 4), `color`
- If `dotted: true`: DottedLine (from dotted_line pkg) with dash/gap lengths
- If `dotted: false`: Flutter Divider with thickness
- Color resolved from themeRepository or param
- **Gotcha:** horizontal Divider ignores height (depends on thickness); vertical Divider (Axis.vertical) uses DottedLine only

## MiSpacing

Empty SizedBox; used for fixed-size spacing placeholders.

**Location:** `lib/src/core/uiComponents/MiSpacing/MiSpacing.dart`

- **JSON key:** (via .internal) N/A for JSON
- No params; always renders `const SizedBox()`
- Useful in JSON-driven layouts where spacing needs to be a named component
- Width/height set via parent (MiRow/MiColumn spacing param or explicit size)

## MiAspectRatio

Constrains child to a fixed aspect ratio.

**Location:** `lib/src/core/uiComponents/MiAspectRatio/MiAspectRatio.dart`

- **JSON key:** (via .internal) N/A for JSON
- Params: `child` (Widget, required), `aspectRatio` (double, required)
- If aspectRatio null/unresolved, returns child unwrapped
- Otherwise wraps in Flutter AspectRatio(aspectRatio: ..., child: child)
- **Gotcha:** requires explicit aspectRatio param; no default; child can be null in param but unwrapping returns null if not resolved

## MiSideSheet

Collapsible side panel with header, highlight lines, and section list.

**Location:** `lib/src/core/uiComponents/MiSideSheet/MiSideSheet.dart`

- **JSON key:** (via .internal; stateful) N/A for JSON; used in MapPageLayout.sideSheet
- Params: `titleText`, `highlightLine1`, `highlightLine2`, `sections` (list of section maps), `borderRadius`, `borderWidth`, `borderColor`
- Renders SingleChildScrollView + Column: title, highlight lines, then sections
- Sections support: button, list, textMatrix, collapsible (same as MiSection)
- Collapsible state persists within MiSideSheet instance; toggles visibility of non-pinned sections
- **Gotcha:** uses MiStatefulWidgetOld base class with StateVariable for collapse state; not fully reactive to cubit updates; border drawn based on borderWidth+borderColor combo
