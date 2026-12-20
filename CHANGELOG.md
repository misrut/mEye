# Changelog

## 4.0.0 (BREAKING)

- **Domain code moved out of mEye (breaking):** cart (`CartPage`, cart cubit and actions), ordering, purchase_ordering, the order/merchant/product/address/category/orderSummary chat messages, `orderCard`, the bottom-sheet order sheet, `PrintAction`, `AcceptOrderAction`, `MarkAsDeliveredAction`, `IDeliveryRepository` and `DeliveryBloc` are no longer in mEye. They now live in a separate package that apps depend on. Apps that used them must add that package and register it through the new extension API.
- **Removed exports (breaking):** `CartPage`, `DeliveryBloc` and `IDeliveryRepository` are no longer exported from `package:meye/meye.dart`. `AppBloc` no longer takes a `deliveryRepository` argument.
- **Extension API (new):** `MiExtension` (actions, builders, newBuilders, pageLayouts, cubits, messageTypes, cardTypes, chatBuilders, lifecycleHooks, mapNoLocationOverlay, settings), `MiExtensionRegistry` (`install` replaces, so repeated installs are idempotent), `AppRepository(extensions:)` (installs once at construction; extension actions are merged under the app's custom actions), `AppBloc(lifecycleHooks:)` with `IAppLifecycleHook`, and the `lib/meye_extend.dart` barrel. See `documentation/core/extension-api.md`.
- **`MiDataKeys` (new):** injectable identity/session key schema (`lib/src/core/config/MiDataKeys.dart`). Defaults are the previous literals. The storage keys `USER_ID` and `TOKEN` must not change, or users are logged out.
- **Dead code removed:** the commented-out `DeliveryBloc`, `DeliveryState`, `LocationBloc`, `LocationState` and `OldNotificationRepository` files.
- **AppBloc user map (bug fix):** on authentication, `global.user` is now a copy, so adding `baseUrl` no longer mutates the user repository's own map.

## Unreleased

- **Text fields follow their data (bug fix):** a `textField` kept the controller it first created for its `value` key, so a bottom sheet reopened for another record, or a field reset by `updateData`, showed the old text and edits no longer matched the data. The controller now follows the bound value whenever it changed since the last build (`MiCubit.syncTextFieldController`, `TextFieldSync`); typing is never overwritten. Screens no longer need `updateTextFieldValue` before opening a sheet. See `documentation/core/ui-components/inputs-and-pickers.md` § MiTextFormField. Test: `test/text_field_sync_test.dart`.
- **Image compression level (new):** `MiImagePicker` accepts `compressionLevel` (`none`, `low`, `medium`, `high`; default `high`, which is the previous behaviour). The level table lives in `ImageCompressionPreset` (`lib/src/core/utils/ImageCompressionPreset.dart`). `ImageFileUtil.compressImage`, `ImageUploadUtil.uploadImage` and `uploadLocalImages` accept an optional level. Level `none` uploads the original file and rejects images over 15 MB (`maxImageSizeKb`). See `documentation/core/ui-components/inputs-and-pickers.md` § MiImagePicker.
- **Batch picker uses `order/getSaleBatches` (change):** `ShowBatchSelectionSheetAction` now calls the read-only `order/getSaleBatches` with only `menu_item_id` and `MERCH_ID`. It no longer resolves inventory access or sends org, user or role fields, and the response no longer includes `unit_cost`. `PurchaseOrderingCubit` no longer passes `org_role`, `merchant_inventory_role`, `merchant_inventory_enabled` or `INVENTORY_ACCESS` to the confirm page.
- **Lock, don't hide (new):** `MiSmallCard`, `MiLargeCard`, `MiGroupCard` and drawer/sidebar tiles (`MiDrawer`, `MiSidebar`) accept optional `locked` (bool or condition map) and `lockedAction` (any action). When `locked` is true the card is faded, its taps are blocked, a lock icon is shown, and a tap runs `lockedAction` instead of the normal action or navigation; tiles still close the drawer first. Unlocked components render exactly as before. Shared rendering lives in `MiLockedOverlay` (new). The host app supplies any popup via `lockedAction`; mEye ships no default message. See `documentation/json-authoring-guide.md` § Locked components.
- **Nested global paths (bug fix):** `${global.<key>.<a>.<b>…}` used to return the whole `global.<key>` value and ignore the rest of the path (e.g. `${global.access.ORG.inventory.access}` returned the `access` map). `DataUtil` now resolves the remaining segments. `${global.<key>}` and `${global.user.<key>}` are unchanged.
- **Nested `global.user` paths (bug fix):** the `global.user` branch had the same flaw — `${global.user.<key>.<a>.<b>…}` returned `user[<key>]` whole. So `${global.user.MY_PRIVILEGES.USER.platform.manage_access}` came back as the whole `MY_PRIVILEGES` map: `equalsTo … true` was never true, and every `MY_PRIVILEGES` check in the merchant apps stayed closed (locks never opened, a gated Settings card never showed, lock-popup text was a map). `DataUtil` now resolves the remaining segments for `global.user` too; a missing leaf is `null`. One-level `${global.user.<key>}` is unchanged.
- **Image picker (change):** `MiImagePicker` re-syncs its previews when the bound `imagePath` is changed from outside (except during an upload) and accepts a new `skipEditor` boolean to upload picked images without opening ProImageEditor. See `documentation/core/ui-components/inputs-and-pickers.md` § MiImagePicker.
- **Tests:** New `test/locked_overlay_test.dart` (runs) and `test/locked_components_test.dart` (card lock icon and locked-tile no-navigation; needs the full package to compile). New `test/data_util_global_user_test.dart` (nested `global.user` paths and the Settings-card condition; also needs the full package to compile, so run it from a host app, e.g. copy it into `merchant-app-web/test/`).

## 3.3.0

- **Drawer on short screens (bug fix):** A phone in landscape (~932×430) was wide enough to be classified `LayoutType.expanded`, so page layouts pinned the nav open as a permanent sidebar and set `Scaffold.drawer` to `null` — leaving it with no way to close — while `drawerMenuButton` hid itself because the layout wasn't `compact`. The permanent-sidebar decision is now height-aware: new `ResponsiveBuilder.hasRoomForPermanentSidebar(Size)` additionally requires `ResponsiveBuilder.minPermanentSidebarHeight` (600px), so short screens keep the dismissible drawer and its menu button. Tablets and desktop are unaffected.
- **`ListPageLayout` drawer parity:** `ListPageLayout` never passed `permanent` to `DrawerRepository.getDrawer` and never built a side nav, unlike `DefaultPageLayout`/`NestedListPageLayout`. On non-compact widths its menu button vanished while its drawer stayed modal, making the nav unreachable. It now follows the same pattern (side nav in a `Row`, FAB/bottom bar recomposed into the body when permanent) and overrides `getPageBodyWidth` so the sidebar isn't squeezed by the base breakpoint box.
- **Single source of truth for the nav:** `MiDrawerButtonBuilder` previously ran its own width check independent of each page layout's check; the two could disagree and strand the user with a drawer and no button. New `DrawerRepository.usePermanentSidebarIn(BuildContext)` is now used by `DefaultPageLayout`, `NestedListPageLayout`, and `ListPageLayout`, with the menu button rendering as its exact inverse. `DrawerRepository.usePermanentSidebar(LayoutType)` is retained for width-only callers (`OrderingPageLayout`/`PurchaseOrderingPageLayout` bottom-sheet padding).
- **Tests:** New `test/responsive_sidebar_test.dart` covers phone portrait/landscape, tablet portrait/landscape, and narrow-tall windows.

## 3.2.0

- **Purchase ordering (new feature):** New `purchase_ordering` feature with its own page layout, cubit, and cart-style batch entry flow — `PurchaseOrderingPageLayout`, `PurchaseOrderingCubit`, `PurchaseCartAddButton`, `BatchEntrySheet`, and `ShowBatchEntrySheetAction`.
- **Cart batch selection:** New `BatchSelectionSheet` UI and `ShowBatchSelectionSheetAction` for selecting cart items in batches; `CartCubit`, `IncrementCartAction`/`DecrementCartAction`, `SetCartItemsAction`, and `ShowOptionsSheetAction` updated to support it. New `EditCartAction`, `CartUtil`, and `OptionsSheetDataUtil` helpers.
- **Listing price support:** Cart/options-sheet pricing now supports listing (strike-through) prices, with a redesigned `OptionsSheet` and order summary (`OrderSummaryCard`).
- **Chat:** `ProductMessageCard` gains richer rendering; new `CollapsibleGroupCard` message grouping component; `OrderCard` and `ChatCubit` tweaks.
- **New core actions:** `PickDateAction`, `RestartAppAction`, `UpdateGlobalDataAction`.
- **New core component:** `MiSection`.
- **UI component overhauls:** `MiDropdown`, `MiLargeCard`, `MiTextFormField`, `MiDatePicker`, `MiCheckbox`, and `MiButtonMenu` reworked for layout/behavior fixes; `MiDrawerButtonBuilder`, `MiText`, and `PageLayout` updated.
- **Ordering:** `OrderingCubit` and `OrderingPageLayout` updated for line-item and layout fixes; `NestedListPageLayout` layout optimizations.
- **`ListManipulatorAction`:** Reworked list manipulation logic; custom order-id support added.
- **Drawer:** `DrawerRepository`/`MiDrawer` bug fixes; global data change propagation added (`UpdateGlobalDataAction`, `CubitHelper`).
- **Docs/tooling:** Full `AGENTS.md`/`CLAUDE.md` routing-map documentation added across `lib/src` and `documentation/`, plus `.claude/commands` and `.claude/agents` for Claude Code task dispatch.

## 3.1.2

- **`create_app` Android NDK preflight:** When Android is included, the generator checks that the NDK version pinned by your Flutter SDK is present and valid (`source.properties` under `ndk/<version>/`). Error output now distinguishes **missing** vs **broken** (incomplete) installs and prints **copy/paste commands** using the resolved **`sdkmanager` path** under your Android SDK (`cmdline-tools/.../bin`), since `sdkmanager` is rarely on `PATH`. If command-line tools are missing, the message points at installing them and shows the expected path pattern. On Windows, broken installs suggest `rd /s /q` before reinstall; elsewhere, `rm -rf`.

## 3.1.1

- **`create_app` global install:** Locate the `meye` package root via `.dart_tool/package_config.json` (and optional `MEYE_PACKAGE_ROOT`) when the executable runs from a Pub global snapshot (`global_packages/.../bin/` has no `pubspec.yaml`). Fixes `Error: could not locate package root (pubspec.yaml).` after `dart pub global activate meye`.

## 3.1.0

- **Pub / `dart pub global activate`:** Bumped **`pro_image_editor` to ^12.3.0**, which no longer depends on `vibration` ^1.x/^2.x, so the graph is compatible with **`vibration` ^3.1.8** (older `pro_image_editor` 5.x required `vibration` &lt;3 and broke resolution).
- **Environment:** Dart **≥3.11** and Flutter **≥3.41** (required by `pro_image_editor` 12.x).
- **Docs / generator:** README and `docs/create_app.md` updated for install paths, `dart pub global activate` versioning, `PATH`, and SDK requirements; interactive `create_app` banner notes the Flutter/Dart floor.

## 3.0.0

- **Release:** Package version **3.0.0** (aligned with git tag `v3.0.0`).
- **Pubspec:** `repository` and `homepage` set for pub.dev.
- **Dependencies:** Constraints and `dependency_overrides` updated so resolution stays consistent across the plugin graph:
  - `archive` — unify transitive `archive` majors.
  - `web` — align `web` for current Dart/Flutter web stacks.
  - `vibration` — pin a current Android–compatible release.
  - `permission_handler_html` — git override (`hpoul/flutter-permission-handler`, ref `permissiondescriptor`) until pub.dev matches `permission_handler` / web APIs.
- **Dev:** `flutter_lints` ^6.0.0.

## 1.0.0

- Initial release.
