Load when: an app-domain package (outside mEye) must plug components, actions, page layouts, cubits, chat message types, lifecycle hooks or settings into mEye, or when wiring `AppRepository` / `AppBloc` in a host app.

# Extension API

mEye is a generic JSON-driven engine. Domain code (orders, cart, delivery, ...) lives in a separate package and plugs in through this API. mEye never imports that package; the dependency points one way only.

The public entry points are exported from `lib/meye_extend.dart` (extension contract, dispatch internals, chat engine) and `lib/meye.dart` (the four extension-contract symbols below are re-exported there too).

## 1. Wiring in a host app

```dart
final repo = AppRepository(
  apiRepository: apiRepository,
  getAppConfig: getAppConfig,
  extensions: [domainExtension],          // installed once, at construction
);

final appBloc = AppBloc(
  appRepository: repo,
  apiRepository: apiRepository,
  userRepository: userRepository,
  storageRepository: storageRepository,
  lifecycleHooks: [domainSessionHook],    // IAppLifecycleHook implementations
);
```

- `AppRepository(extensions:)` calls `MiExtensionRegistry.install(extensions)` exactly once per construction, before `MiFactory.custom` is built. Its `customActions` become `{...extension.actions, ...customActions}`, so the app's own custom actions win over extension actions. Builders are merged as `{...extension.builders, ...customComponents}` and `{...extension.newBuilders, ...newBuilders}`, so the host app's own entries always win over those of an installed extension.
- `AppBloc(lifecycleHooks:)` takes a list of `IAppLifecycleHook` (default `const []`). `AppBloc` runs the hooks of the installed extensions (`MiExtensionRegistry.current.lifecycleHooks`) first, then the ones passed here. Pass per-app instances (for example a repository created in `main.dart`) through the argument; a static extension cannot hold them.

## 2. `MiExtension`

File: `lib/src/core/extension/MiExtension.dart`. An immutable bag of contributions. Every field defaults to empty.

| Field | Type | Consumed by | Key / meaning |
|-------|------|-------------|---------------|
| `actions` | `Map<String, MiAction>` | `AppRepository.customActions` (merged with the app's custom actions) | `actionType` -> action. Use this for domain actions instead of `MiCubit.defaultActionProcessors`. |
| `builders` | `Map<String, IMiWidgetBuilder>` | `MiFactory.custom(additionalBuilders:)` | `componentName` -> old-style builder (deprecated pattern). |
| `newBuilders` | `Map<String, MiWidgetFactory>` | `MiFactory.custom(additionalNewBuilders:)` | `componentName` -> `Widget Function(ComponentConfig)` (new pattern). |
| `pageLayouts` | `Map<String, MiPageLayoutFactory>` | `PageLayout` (fallback lookup by layout `typeValue`) | `pageLayout` typeValue -> `PageLayout Function(ComponentConfig)`. |
| `cubits` | `Map<String, MiCubitFactory>` | `CubitHelper` (built lazily, only for the selected key) | `feature` value or layout `component` name -> `MiCubit Function(BuildContext)`. |
| `messageTypes` | `Map<String, String>` | chat `MessageBuilder` | chat `messageType` -> `componentName` resolved through `MiFactory`. |
| `cardTypes` | `Map<String, String>` | `ChatMessageCardBuilder` | chat card `messageType` -> `componentName`. |
| `chatBuilders` | `Map<String, IMiWidgetBuilder>` | `ChatCubit.getAdditionalBuilders()` | extra chat builders. |
| `groupItemBuilders` | `Map<String, MiGroupItemBuilder>` | chat `CollapsibleGroupCard` | item type -> widget builder for the items inside a collapsible group. Known key: `product`. Nothing is rendered for an item type without a builder. |
| `lifecycleHooks` | `List<IAppLifecycleHook>` | `AppBloc` | Hooks notified on authenticate / unauthenticate; run before the hooks passed to `AppBloc(lifecycleHooks:)` (section 4). |
| `mapNoLocationOverlay` | `MiMapOverlayBuilder?` | `MapPageLayout` ("no location shared" overlay) | `Widget? Function(BuildContext, Map? data)`; return null to render nothing. |
| `settings` | `Map<String, String>` | `MiExtensionRegistry.setting(key)` | Free-form string settings. mEye ships no defaults: a missing setting means "feature off". |

Known `settings` keys:

| Key | Meaning |
|-----|---------|
| `chat.defaultSenderAvatarUrl` | Avatar used for chat senders without their own image. |
| `chat.imageBaseUrl` | Base URL prepended to relative chat image paths. |
| `chat.brandSenderName` | Display name of the brand sender in chat. |
| `chat.botPageUrl` | Page URL opened by the chat bottom bar's send-to-bot button. Unset hides the button. |

`MiExtension.merge(other)` unions the maps (entries of `other` win), concatenates `lifecycleHooks`, and takes `other.mapNoLocationOverlay ?? mapNoLocationOverlay`.

## 3. `MiExtensionRegistry`

File: `lib/src/core/extension/MiExtensionRegistry.dart`. A static, process-wide holder.

- `current`: the merged extension currently installed (empty until `install` is called).
- `install(List<MiExtension>)`: **replaces** `current` with the merge of the list. Calling it again replaces, never accumulates, so it is idempotent for the same list.
- `setting(String key)`: returns `current.settings[key]` or null.
- `reset()`: test helper, sets `current` back to empty.

Why a registry: `PageLayout`, `CubitHelper`, the chat `MessageBuilder` and `MapPageLayout` are static and have no `AppRepository` in scope, so they read `MiExtensionRegistry.current`.

## 4. `IAppLifecycleHook` and `AppBloc(lifecycleHooks:)`

File: `lib/src/core/extension/IAppLifecycleHook.dart`.

```dart
abstract class IAppLifecycleHook {
  Future<void> onAuthenticated();
  void onUnauthenticated();
}
```

`AppBloc` calls every hook in order:
- `onUnauthenticated()` when the session is cleared (auth status `unauthenticated`, before the state is emitted).
- `await onAuthenticated()` after the user is loaded and the state is emitted (auth status `authenticated`).

## 5. `meye_extend.dart` barrel

`lib/meye_extend.dart` is the barrel an extension package imports. It exports the extension contract (`IAppLifecycleHook`, `MiExtension`, `MiExtensionRegistry`, `MiDataKeys`), dispatch internals (`MiFactory`, `IMiWidgetBuilder`, `PageLayout`, `ParamDeprecated`), base widgets, common components (`MiText`, `MiButton`, `MiIcon`, `NestedListPageLayout`), helpers, `MapCubit`, and the generic chat engine (`ChatCubit`, `ChatMessageCardHelper`, `ChatMessageCard`, `ChatMessageCardList`, `Message`). Do not import `package:meye/src/...` from an extension package; use the barrel or `package:meye/meye.dart`.

## 6. `MiDataKeys`

File: `lib/src/core/config/MiDataKeys.dart`. An injectable, immutable schema for the identity/session keys mEye reads and writes. Defaults equal the literals mEye used before the class existed; `MiDataKeys.defaults` is the default instance.

| Field | Default | Role |
|-------|---------|------|
| `userId` | `'USER_ID'` | Response/request key holding the user id. |
| `merchId` | `'MERCH_ID'` | Response key holding the merchant id. |
| `merchRole` | `'MERCH_ROLE'` | Response key holding the user's role inside the merchant. |
| `userType` | `'USER_TYPE'` | Response key holding the user type. |
| `merchantType` | `'MERCHANT_TYPE'` | Response key holding the merchant type. |
| `userStorageKey` | `'USER_ID'` | Secure-storage key for the persisted user id. |
| `tokenStorageKey` | `'TOKEN'` | Secure-storage key for the persisted auth token. |
| `responseDataKey` | `'DATA'` | API envelope key holding the payload. |
| `userWorkflow` | `'user'` | `/gl` workflow used to fetch the current user. |
| `getUserDetailsAction` | `'getUserDetails'` | `/gl` action used to fetch the current user. |

**WARNING:** `userStorageKey` and `tokenStorageKey` are secure-storage keys. Changing them logs every installed user out. Only change them together with a migration.

## Related

- Core conventions and sync-set: `lib/src/core/AGENTS.md` (section "Extension API").
- Actions catalog: `documentation/core/actions.md`.
- Repositories: `documentation/core/repositories.md`.
- Hub: `documentation/core/INDEX.md`.
