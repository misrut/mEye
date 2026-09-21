# Features

Feature-level implementations: multi-cubit systems, specialized UI, and domain-specific actions.
Every feature now has a **deep doc set** (`1-functional-guide/`, `2-developer-guide/`, small features
add `3-implementation/` only where there's enough real content) under `<feature>/` — start at each
feature's `1-functional-guide/README.md`. The flat `.md` files below remain as quick-reference summaries.

| Feature | Quick reference | Deep docs |
|---|---|---|
| chat | [chat/overview.md](./chat/overview.md) — 16 message types, ChatCubit, action directives | [chat/1-functional-guide/README.md](./chat/1-functional-guide/README.md) |
| cart | [cart.md](./cart.md) — 12 actions, options/batch sheets, CartCubit | [cart/1-functional-guide/README.md](./cart/1-functional-guide/README.md) |
| location | [location.md](./location.md) — LocationBloc/DeliveryBloc (mostly commented-out, only ILocationRepository is active) | [location/1-functional-guide/README.md](./location/1-functional-guide/README.md) |
| page-layouts | [page-layouts.md](./page-layouts.md) — the 6 top-level `page.json` layout components | [page-layouts/1-functional-guide/README.md](./page-layouts/1-functional-guide/README.md) |
| auth | (see simple-features.md) — Google sign-in, credential persistence | [auth/1-functional-guide/README.md](./auth/1-functional-guide/README.md) |
| drawer | (see misc-ui.md) — nav drawer/sidebar | [drawer/1-functional-guide/README.md](./drawer/1-functional-guide/README.md) |
| navigation | (see misc-ui.md) — `MiRouter`, the base class every host app subclasses | [navigation/1-functional-guide/README.md](./navigation/1-functional-guide/README.md) |
| theme | (see simple-features.md) — centralized color palette, Material 3 ColorScheme fallback | [theme/1-functional-guide/README.md](./theme/1-functional-guide/README.md) |
| notification | (see simple-features.md) — FCM + local notifications; `OldNotificationRepository` is dead/commented-out code | [notification/1-functional-guide/README.md](./notification/1-functional-guide/README.md) |
| popup | (see misc-ui.md) — config-driven modal system | [popup/1-functional-guide/README.md](./popup/1-functional-guide/README.md) |
| bottomSheet | (see misc-ui.md) — pluggable sheet-type dispatch (`IMiBottomSheetBuilder`), a real extension point | [bottomSheet/1-functional-guide/README.md](./bottomSheet/1-functional-guide/README.md) |
| progressForm | (see misc-ui.md) — multi-step form | [progressForm/1-functional-guide/README.md](./progressForm/1-functional-guide/README.md) |
| slivers | (see misc-ui.md) — sliver app bar with tabs/fade | [slivers/1-functional-guide/README.md](./slivers/1-functional-guide/README.md) |
| snackbar | (see misc-ui.md) — direct-action and stream-based toast modes | [snackbar/1-functional-guide/README.md](./snackbar/1-functional-guide/README.md) |

Original flat summaries, still useful for a one-paragraph overview:

| Document | Purpose |
|----------|---------|
| [simple-features.md](./simple-features.md) | Five self-contained features: authentication (GAuthRepository), UI layout, notifications (MiNotification), popups (PopupRepository), and theming (ThemeRepository). |
| [misc-ui.md](./misc-ui.md) | Bottom sheets, drawer/sidebar, `MiRouter` (the base class host-app routers extend), progress form, sliver app bar, and snackbars. |
