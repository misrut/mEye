# UI Components

100+ JSON-driven Flutter widgets for building pages, layouts, forms, and data displays. All components extend `MiStatelessWidget` or `MiStatefulWidget`, register with MiFactory via component key, and accept ComponentConfig for builder instantiation.

| Document | Purpose |
|----------|---------|
| [base-and-buttons.md](./base-and-buttons.md) | Base classes (MiStatelessWidget, MiStatefulWidget, builder interface) and button components (MiButton, MiBackButton, MiShareButton, menus, etc.). |
| [cards-and-containers.md](./cards-and-containers.md) | Card and container widgets: MiLargeCard, MiSmallCard, MiGroupCard, MiBottomCard, MiContainer, MiDiscoveryCard, etc. with styling and tap handlers. |
| [layout-and-navigation.md](./layout-and-navigation.md) | Layout and navigation widgets: MiPage, MiColumn, MiRow, PageLayout variants (Default, Chat, List, Filter, etc.), MiTabs, MiSection, headers. |
| [inputs-and-pickers.md](./inputs-and-pickers.md) | Form and input widgets: MiTextFormField, MiRichTextEditor (Markdown), MiSearchField, MiDropdown, MiCheckbox, MiDatePicker, MiTimePicker, MiRadio, toggles, etc. |
| [media-data-misc.md](./media-data-misc.md) | Media (MiNetworkImage, MiImageCarousel), data (MiTable, MiLineChart, MiTableCalendar), and utility widgets (MiTabs, MiText, MiIcon, webview, listener, tooltip). |

**Deep docs:** dispatch mechanism, prop-binding/data internals, and extension steps now live under
[1-functional-guide/](./1-functional-guide/README.md), [2-developer-guide/](./2-developer-guide/README.md),
[3-implementation/](./3-implementation/README.md) — the category files above stay as the quick-lookup layer.

**Note:** mEye maintains a Docusaurus component documentation site at `docs/docs/Components/` for historical reference and designer browsing, though this file is the current technical reference.
