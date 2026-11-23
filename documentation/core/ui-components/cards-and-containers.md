# Cards & Containers

Card and container components render structured layouts built via `ComponentConfig` and `Param` system. Cards expose content via Builder classes (e.g., `MiLargeCardBuilder`); containers wrap child widgets with optional borders, shadows, and tap handlers.

## CardWithBgPageLayout

Scrollable page layout with centered white card and optional circular background decoration.

**Location:** `lib/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart`

**JSON key:** `"component": "cardWithBgPageLayout"`

- `header` (Widget) — optional header component
- `body` (List<Widget>) — page content inside white card
- `bodySpacing` — spacing between body children (default 20)
- `footer` (Widget) — optional footer
- `canRefresh` — enables refresh gesture
- `bgColor: "circles"` — renders decorative layered ovals behind page instead of solid color
- `crossAxisAlignment`, `mainAxisAlignment` — layout alignment for body
- `layoutConfig` (e.g., "3-1") — grid/flex layout hints passed to MiColumn

## MiBottomCard

Draggable bottom sheet card with scrollable content area.

**Location:** `lib/src/core/uiComponents/MiBottomCard/MiBottomCard.dart`

**JSON key:** `"component": "bottomCard"`

- `childComponent` (Map) — single nested component to build
- `minChildSize: 0.2`, `initialChildSize: 0.3`, `maxChildSize: 0.45` — hardcoded draggable sheet sizes
- Static controller (`_scrollController`) — shared across instances; resets on nav
- **Gotcha:** Limited to single child; resize behavior not configurable via JSON

## MiBottomSheet

Order-focused draggable bottom sheet (deprecated stateful API; use `MiBottomCard` for new code).

**Location:** `lib/src/core/uiComponents/MiBottomSheet/MiBottomSheet.dart`

**componentName:** `"bottomSheet"`

- `orderData` (Map) — order details; displays order ID, items, charges/discounts
- State: `showOrderDetails` (boolean) — toggle between summary and full breakdown
- Hardcoded for order/delivery context; reads `DELIVERY_BOY_FIRST_NAME`, `CUST_ORDER_STATUS`, etc.
- Renders buttons and links based on user role and order status
- **Gotcha:** Tightly coupled to order domain; not reusable for other content

## MiCollapsibleCard

Collapsible card with header, pinned/unpinned sections, and optional print action (older API).

**Location:** `lib/src/core/uiComponents/MiCollapsibleCard/MiCollapsibleCard.dart`

**componentName:** `"collapsibleCard"`

- `sections` (List) — array of section configs (`{sectionType, pin, ...}`)
- `sectionType` — "button", "list", "textMatrix", or "collapsible" (nested)
- `pin: true` — section always visible when card collapsed; others hidden
- `highlightLine1`, `highlightLine2` — bold/secondary text in header
- `print`, `printAction` — PDF export via `printDoc()` method
- `headerSection` (List) — optional fixed header row
- **Gotcha:** Uses deprecated `ParamDeprecated` system; prints to PDF (requires `pdf` package)

## MiContainer

Minimal styled container with border, shadow, optional border radius, and tap action.

**Location:** `lib/src/core/uiComponents/MiContainer/MiContainer.dart`

**JSON key:** `"component": "container"`

- `child` (Widget) — single child widget
- `borderRadius`, `borderWidth`, `borderColor` — stroke styling
- `action` (dynamic) — optional JSON action on tap
- Wraps child in `GestureDetector`; silently no-op if action is null
- Resolves color from theme if border present but color not set

## MiCondition

Conditional renderer that resolves a param and builds component or returns null.

**Location:** `lib/src/core/uiComponents/MiCondition/MiCondition.dart`

**componentName:** `"condition"`

- `condition` (dynamic) — key, string, Map, or Widget
- If resolves to Widget, render as-is; otherwise try `buildComponent()`
- Streams state changes via cubit.stream
- Returns SizedBox.shrink() if condition null/unresolved
- Useful for optional sections in JSON-driven layouts

## MiGroupCard

Group of items under a title with optional buttons and searchable list.

**Location:** `lib/src/core/uiComponents/MiGroupCard/MiGroupCard.dart`

**JSON key:** `"component": "groupCard"`

- `locked`, `lockedAction` — lock-don't-hide option; see [Locked components](../../json-authoring-guide.md#locked-components)
- `listKey` (String) — state key for list items
- `title`, `titleColor`, `titleSize`, `titleStyle`, `titleWeight`, `titleCasing` — header styling
- `buttons` (List) — right-aligned action buttons
- `childComponent` (Map) — component config per list item
- `spacing` — gap between items (default handled by MiListView)
- `searchable` — filter items by `match` flag in state
- `layoutConfig` (e.g., '3-1') — responsive grid layout
- **Gotcha:** Delegates rendering to MiListView; requires `listKey` to point to array in state

## MiGroupCardList

Wrapper that renders multiple MiGroupCards from nested list structure.

**Location:** `lib/src/core/uiComponents/MiGroupCardList/MiGroupCardList.dart`

**JSON key:** `"component": "groupCardList"`

- `listKey` (String) — outer list key (groups)
- `innerListKey` (String) — inner list key per group (items)
- `spacing`, `innerSpacing` — gaps between groups and items
- `title`, `titleColor`, `titleSize`, `buttons` — per-group header config
- `childComponent` — per-item component
- Filters hidden items via `match: false` if searchable
- Iterates list and passes `newWidgetArgs` for scoped resolution

## MiLargeCard

Stateful card with multi-section layout, collapsible content, and header row.

**Location:** `lib/src/core/uiComponents/MiLargeCard/MiLargeCard.dart`

**JSON key:** `"component": "largeCard"`

- `highlightLine1`, `highlightLine2` — bold/secondary header lines
- `sections` (List) — nested section configs (same types as MiCollapsibleCard)
- `borderRadius` (default 16), `borderWidth`, `borderColor` (default "neutral90") — styling
- `locked`, `lockedAction` — lock-don't-hide option; a locked card's tap runs `lockedAction` instead of collapsing; see [Locked components](../../json-authoring-guide.md#locked-components)
- `collapsible` — toggle collapse state on tap; overrides action
- `reverseCollapsible` — start expanded instead of collapsed
- `showCollapsibleText` — display "Show/Hide Summary" label and arrow
- `collapsibleText` — custom label (default "Summary")
- `headerSection` (List) — optional pinned header row with alignment/sizing options
- `headerMainAxisAlignment`, `headerCrossAxisAlignment` — header layout
- `headerSectionFixedHeight` (default false) — lock header height to `headerSectionHeight`
- **Gotcha:** Stateful collapse shared per instance; does not persist across nav

## MiSmallCard

Compact card with up to 4 text lines, optional leading image, and up to 2 action buttons.

**Location:** `lib/src/core/uiComponents/MiSmallCard/MiSmallCard.dart`

**JSON key:** `"component": "smallCard"`

- `line1`, `line2`, `line3`, `line4` (dynamic) — text or widget array; auto-wrapped in MiRow
- `image` (String or List<String>) — URL(s) for 56x56 image in leading slot
- `button1`, `button2` — action buttons (bottom-right, stacked)
- `leadingButton` — alternative to image; shown if image absent
- `action` (dynamic) — JSON action on card tap
- `locked`, `lockedAction` — when `locked` is true the card is faded, taps are blocked, a lock icon shows at the top-right, and a tap runs `lockedAction`; see [Locked components](../../json-authoring-guide.md#locked-components)
- `borderRadius` (default 16), `borderWidth`, `borderColor` — styling
- Text defaults: line1 16pt bold, line2 15pt normal, line3 14pt light, line4 15pt medium
- **Gotcha:** Image replaces leadingButton; lines wrap via MiRow with flexible children

## MiDiscoveryCard

Minimal discovery/showcase card (mostly a stub; intended for image-focused displays).

**Location:** `lib/src/core/uiComponents/MiDiscoveryCard/MiDiscoveryCard.dart`

**JSON key:** `"component": "discoveryCard"`

- `imageChild` (Widget) — required image component (fitted box)
- `line1`, `line2`, `line3`, `line4` (dynamic) — text lines (not currently rendered)
- `borderRadius`, `action` — standard styling and tap handler
- Text layout defined but unused in build; likely placeholder for future expansion

## MiOrderCard

Order-specific card (older stateful API; use `MiLargeCard` with order data for new code).

**Location:** `lib/src/core/uiComponents/MiOrderCard/MiOrderCard.dart`

**componentName:** `"orderCard"`

- `orderData` (Map) — order details; reads `CUST_ORDER_ID`, `CUST_ORDER_STATUS`, `ORDER_PAYMENT_STATUS`, etc.
- `isDeliveryCard` (bool) — show delivery-boy actions instead of merchant/customer actions
- State: `showOrderSummary`, `showOrderDetails` (booleans) — toggle sections
- Status-driven buttons: pending/in-progress/awaiting/delivered show different actions
- Renders order summary (items, charges, discounts, total)
- Phone/location icons trigger calls and map navigation
- Print icon (stub; no implementation)
- **Gotcha:** Tightly coupled to order domain; hardcoded status strings from Constants

## MiLargeCardOld

Legacy collapsible card (older API using `ParamDeprecated`; replaced by MiLargeCard).

**Location:** `lib/src/core/uiComponents/MiLargeCard/MiLargeCardOld.dart`

- Deprecated; do not use in new code
- See MiLargeCard for current version
