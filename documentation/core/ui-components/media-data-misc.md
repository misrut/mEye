# UI Components: Media, Data & Misc

JSON-driven display and data widgets. Media components (carousel, image, video) render visual content; data components (table, list, chart, calendar) render structured data; utility components (tabs, text, tooltip, webview, listener) provide common patterns and interop.

## Media & Images

### MiIcon

Render Flutter Material Icons or SVG icons with color and size resolution.

**Location:** `lib/src/core/uiComponents/MiIcon/MiIcon.dart`

**JSON component key:** `"icon"`

- `icon` — icon name (resolved to IconData via helper) or raw SVG string (starts with `<svg`)
- `size` — icon size in logical pixels; applies to both Material and SVG
- `color` — theme color name (e.g. "primary") or hex; resolved via `resolveColor()`
- `width`, `height`, `padding`, `margin`, `alignment` — container layout props
- **Gotcha:** SVG color filtering uses `ColorFilter.mode` with `srcIn` blend; Material icons use native color param

### MiImageCarousel

Carousel slider for images and videos with dots indicator and preview/zoom options. **Deprecated** — uses old base class `MiStatelessWidgetDeprecated`.

**Location:** `lib/src/core/uiComponents/MiImageCarousal/MiImageCarousal.dart`

- `imageUrls` — list of image/video URLs or single URL string
- `previewNextImage: true` — enables enlarge-on-center mode via CarouselSlider; false uses PageView
- `autoPlay`, `viewportFraction`, `enlargeFactor` — carousel animation options
- `borderRadius`, `aspectRatio` — image clipping and size
- Detects video by file extension (.mp4, .mov, .avi, .mkv, .webm); plays inline via `SimpleVideoPlayer`

### MiNetworkImage

Load and display images from network URL, base64, or assets, with shimmer loading and error fallback.

**Location:** `lib/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart`

- `imageUrl` — network URL (list or string); resolved via `ImageUrlUtil.resolve()` to prepend base URL
- `base64Image` — base64-encoded image bytes (skips network); decoded and rendered as `Image.memory`
- `assetPath` — local asset file path (fallback)
- `borderRadius` — clip radius
- Web uses `Image.network` directly; mobile uses `FastCachedImage` with shimmer loading
- **Variants:**
  - `ImageViewDialog` — full-screen carousel viewer for image list with pinch-zoom and video support
  - `MiNetworkImageWithDialog` — tappable image that opens `ImageViewDialog` on tap

### MiLineChart

Smooth line/area chart with interactive crosshair and tooltip, using `graphic` package.

**Location:** `lib/src/core/uiComponents/MiLineChart/MiLineChart.dart`

**JSON component key:** `"lineChart"`

- `lineData` — list of data objects (e.g. `[{x: "Jan", y: 100}, ...]`)
- `xVariableKey`, `yVariableKey` — field names in each data object to use as X/Y axes
- `lineWidth` — stroke width; default 1
- `lineColor` — theme color (default "tertiary"); applies to line and area (20% opacity fill)
- `header` — optional list of widgets rendered above chart (e.g. title, legend)
- Fixed 16:9 aspect ratio; Y-axis auto-scales; X-axis uses ordinal ticks

## Data Display

### MiListView

Responsive list or grid view with search filtering and empty state.

**Location:** `lib/src/core/uiComponents/MiListView/MiListView.dart`

**JSON component key:** `"listView"`

- `listKey` — state key for list data (array)
- `childComponent` — component config to render per item (receives `widgetArgs` with `${[index]}` context)
- `searchable: true` — hides items where `match: false` (filtered by search action)
- `layoutConfig` — layout grid string (e.g. "3-1"); controls cross-axis count via ResponsiveBuilder
- `spacing` — gap between items; default 20
- `emptyDisplayText` — message when list empty; default "No Data"
- Single column uses `ListView.builder`; multi-column uses `DynamicHeightGridView`

### MiTable

Tabular data display with optional row selection and responsive compact view on mobile.

**Location:** `lib/src/core/uiComponents/MiTable/MiTable.dart`

**JSON component key:** `"table"` (legacy)

- `data` — list of row objects
- `columns` — list of `{title, key, width, flex}` column configs; width: "flex" (default), "intrinsic", or fixed num
- `canSelectRow` — enable checkbox selection on rows
- `allowMultipleSelectRow: true` — allow multiple rows; false limits to single selection
- `selectedRowKey` — state key to store selected row(s)
- `onSelectRow` — action invoked on row select
- Compact mode (mobile/compact layout): stacks cell label + value vertically; desktop: standard table
- Alternating row colors (neutral98/neutral100); header uses secondaryContainer

### MiTableCalendar

Interactive calendar with day selection, range tracking, and event markers.

**Location:** `lib/src/core/uiComponents/MiTableCalendar/MiTableCalendar.dart`

**JSON component key:** `"tableCalendar"`

- `firstDay`, `lastDay` — selectable date range (ISO string or `${key}` reference)
- `selectedDayKey` — state key to store/read selected date (YYYY-MM-DD ISO format)
- `initialFocusedDay` — start view month (default today)
- `headerVisible: true` — show month/year picker header
- `calendarFormat` — "month" (default), "week", or "twoWeeks"
- `startingDayOfWeek` — "sunday" (default) or "monday"
- `eventsKey` — optional state key for events: list of `{dateKey, countKey}` or map of `"YYYY-MM-DD" -> count`
- `dateKey`, `countKey` — field names in event list items; defaults "date", "count"
- `onDaySelectedAction`, `onRangeChangedAction` — actions on day select or format change
- `rangeStartKey`, `rangeEndKey` — state keys for visible range start/end (YYYY-MM-DD)
- Event dots rendered at bottom of each day; range-changed action runs before day-selected

## Interaction & Content

### MiTabs

Tab selector with highlight underline and optional expansion to full width.

**Location:** `lib/src/core/uiComponents/MiTabs/MiTabs.dart`

**JSON component key:** `"tabs"`

- `tabs` — list of `{label, value}` tab objects
- `valueKey` — state key to store/read selected value (matched against `value` in tabs array)
- `initialValue` — fallback if `valueKey` empty/unset
- `onChangedAction` — action invoked on tab select
- `expand: true` — tabs fill available width; false: size to content
- `labelFontSize` — text size; default 14
- Selected tab shows white background; unselected uses lighter shade
- **Gotcha:** custom `onChangedAction` receives no args; use `valueKey` to access selection

### MiText

Display text with typography presets, styling, collapsible "show more", and text transforms.

**Location:** `lib/src/core/uiComponents/MiText/MiText.dart`

**JSON component key:** `"text"`

- `text` — content string (required)
- `size` — font size in logical pixels; default 16
- `weight` — font weight (int 100–900 or name); resolved via `FontWeightHelper`
- `style` — preset name (pulls size/weight/family from theme); overridable by explicit params
- `fontFamily` — Google Fonts name (e.g. "Poppins"); uses Google Fonts API
- `localFontFamily` — local/bundled font name (e.g. "Manrope"); overrides Google Font
- `lineHeight`, `letterSpacing` — text spacing multiplier/px
- `maxLines` — clip text; used with `collapsible`
- `collapsible: true` — render `ReadMoreText` with "show more/less" toggle; false: plain `Text` with ellipsis
- `casing` — "uppercase", "lowercase", "normal"
- `decoration` — text decoration (underline, strikethrough, etc.); resolved via `TextDecorationHelper`
- Color defaults to theme "t1"; resolved at build time

### MiTooltipButton

Info icon with optional helper text and tap action.

**Location:** `lib/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart`

**JSON component key:** `"tooltipButton"`

- `actionName` — action to invoke on tap (optional; no-op if null)
- `helperText` — text displayed next to icon (optional)
- `fontSize` — text size; applies to helper text
- `color` — icon color; resolved via theme
- Renders as `Icon(Icons.info)` + optional text label in a Row
- **Gotcha:** no tooltip overlay; helper text is static; "tooltip" is a misnomer

### MiWebView

In-app WebView for loading URL or HTML, with JS handlers and event listeners.

**Location:** `lib/src/core/uiComponents/MiWebView/MiWebView.dart`

**Widget name:** `MiWebViewWidget`

- `url` — URL to load (auto-resolved with base URL on mobile/native)
- `html` — base64-encoded HTML string (alternative to url)
- `javascriptHandlers` — list of `{handlerName, argsKey, action, returnData}` for mobile JS interop
- `webEventListeners` — list of `{eventName, eventDataKey, action}` for web postMessage events
- `onCloseAction` — action invoked when WebView closed (back button or JS `closeWebView()`)
- `onCloseDataKey` — state key to store close data from JS handler
- Mobile uses `flutter_inappwebview` with JS handler registration; web uses `window.addEventListener` for postMessage
- **Gotcha:** console messages intentionally not logged (avoid logging PII/tokens)

### StreamListener

Wrapper widget that subscribes to one or more streams without rebuilding child on events.

**Location:** `lib/src/core/uiComponents/StreamListener/StreamListener.dart`

- `listeners` — list of functions `(BuildContext) => StreamSubscription`; each called in `initState`
- `child` — widget to render; never rebuilt even if streams emit
- Subscriptions automatically cancelled in `dispose`
- Useful for side-effects (e.g. show snackbar, navigate) without triggering full rebuild

## List Manipulation

### MiReorderList

Drag-reorder list view with optional card styling and two-line item display.

**Location:** `lib/src/core/uiComponents/MiReorderList/MiReorderList.dart`

- `listKey` — state key for list of items (each item is a map)
- `pageItemCardLine1`, `pageItemCardLine2` — optional state keys for text lines rendered per item
- Uses `ReorderableListView.builder` with swish animation on drag; emits reordered list to state
- Renders items as cards (white bg, shadow, rounded); reorder icon on right
- Line1/Line2 styled as title/subtitle
- **Variant:** `MiReorderListPage` — full-page wrapper with header, save button, and init API call
