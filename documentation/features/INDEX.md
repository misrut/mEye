# Features

Feature-level implementations: multi-cubit systems, specialized UI, and domain-specific actions.

| Document | Purpose |
|----------|---------|
| [chat/overview.md](./chat/overview.md) | Dynamic chat UI powered by ChatCubit, 16 message types (text, image, cards, products, orders, etc.), action directives, and real-time updates. See chat/cubit-and-actions.md, chat/ui-shell.md, and chat/message-types/ for details. |
| [location.md](./location.md) | Location tracking and delivery workflows via LocationBloc and DeliveryBloc hierarchies; ILocationRepository (Geolocator) and IDeliveryRepository (order lifecycle). Currently commented-out architectural reference. |
| [simple-features.md](./simple-features.md) | Five self-contained features: authentication (GAuthRepository), UI layout, notifications (MiNotification), popups (PopupRepository), and theming (ThemeRepository). |
