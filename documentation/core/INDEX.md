# Core Framework Documentation

JSON-driven dispatch layer: MiFactory (component resolution), MiProcessor (data transform), MiAction (behavior), MiCubit (state orchestration).

## For Your Role

**New to mEye?** Start with the [Functional Guide](1-functional-guide/) — plain-English explanation of what the core does and why.

**Extending the core?** Read the [Developer Guide](2-developer-guide/) — architecture, conventions, adding actions/components.

**Implementing features?** Use [Implementation Reference](3-implementation/) — action catalog, repositories, exceptions, known limitations.

## Reference Documentation

Reference docs for deep dives on specific systems:

| Document | Purpose |
|----------|---------|
| [state-and-models.md](./state-and-models.md) | State management via MiCubit (action dispatch, cubit base), MiState (immutable state container), PageState (lifecycle enum), ComponentConfig (builder config bundle). |
| [exceptions.md](./exceptions.md) | Custom exception hierarchy: MiException (main), CustomException (legacy), ValidationException, SnackbarException, DoNothingException; caught and handled in MiCubit.handleError(). |
| [repositories.md](./repositories.md) | Data access layer: StorageRepository (encrypted storage), APIRepository (HTTP), AppRepository (app state), IUserRepository (user data), IMiReportingRepository (error reporting). |
| [helpers-and-utils.md](./helpers-and-utils.md) | 24 static utility/converter files: AlignmentHelper, ColorHelper, EdgeInsetsHelper, DataUtil, NetworkImageUtil, etc. Transform JSON-like values to Flutter types. |
| [actions.md](./actions.md) | Action dispatch reference: ~35 MiAction subclasses covering navigation, data updates, forms, list/string/math operations, API calls, device access, clipboard, timers, and app lifecycle. |
| [ui-components/INDEX.md](./ui-components/INDEX.md) | UI component system: 100+ JSON-driven widgets organized by category (base, buttons, cards, layout, input, media, data). |
| [extension-api.md](./extension-api.md) | Extension API for app-domain packages: MiExtension fields and their consumers, MiExtensionRegistry, IAppLifecycleHook with AppBloc(lifecycleHooks:), AppRepository(extensions:), meye_extend.dart barrel, MiDataKeys. |

← Back to [mEye documentation hub](../INDEX.md)
