# Core Infrastructure

Core state management, data models, action dispatch, repositories, and UI component system.

| Document | Purpose |
|----------|---------|
| [state-and-models.md](./state-and-models.md) | State management via MiCubit (action dispatch, cubit base), MiState (immutable state container), PageState (lifecycle enum), ComponentConfig (builder config bundle). |
| [exceptions.md](./exceptions.md) | Custom exception hierarchy: MiException (main), CustomException (legacy), ValidationException, SnackbarException, DoNothingException; caught and handled in MiCubit.handleError(). |
| [repositories.md](./repositories.md) | Data access layer: StorageRepository (encrypted storage), APIRepository (HTTP), AppRepository (app state), IUserRepository (user data), IMiReportingRepository (error reporting). |
| [helpers-and-utils.md](./helpers-and-utils.md) | 24 static utility/converter files: AlignmentHelper, ColorHelper, EdgeInsetsHelper, DataUtil, NetworkImageUtil, etc. Transform JSON-like values to Flutter types. |
| [actions.md](./actions.md) | Action dispatch reference: ~30 MiAction subclasses covering navigation, data updates, forms, list/string/math operations, API calls, device access, clipboard, timers, and app lifecycle. |
| [ui-components/INDEX.md](./ui-components/INDEX.md) | UI component system: 100+ JSON-driven widgets organized by category (base, buttons, cards, layout, input, media, data). |
