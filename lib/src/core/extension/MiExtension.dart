import 'package:flutter/widgets.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/extension/IAppLifecycleHook.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/PageLayout/PageLayout.dart';

/// Builds a widget from a JSON component config (new-style builder).
typedef MiWidgetFactory = Widget Function(ComponentConfig config);

/// Builds a page layout from a JSON component config.
typedef MiPageLayoutFactory = PageLayout Function(ComponentConfig config);

/// Builds the cubit for a page/feature. Called lazily, only for the selected key.
typedef MiCubitFactory = MiCubit Function(BuildContext context);

/// Builds one item widget inside a chat collapsible group.
typedef MiGroupItemBuilder = Widget Function({
  required MiCubit cubit,
  required Map widgetArgs,
  required dynamic data,
  required bool active,
  required Map action,
});

/// Builds the "no location shared" overlay of the map page layout.
/// Return null to render nothing.
typedef MiMapOverlayBuilder = Widget? Function(
  BuildContext context,
  Map? data,
);

/// Everything an external package can plug into mEye. Install it through
/// `AppRepository(extensions: [...])`.
///
/// All keys are the exact strings the JSON refers to (actionType,
/// componentName, pageLayout typeValue, chat messageType, ...).
class MiExtension {
  /// actionType -> action. Merged into the app's custom actions.
  final Map<String, MiAction> actions;

  /// componentName -> old-style builder. Merged into `MiFactory` builders.
  final Map<String, IMiWidgetBuilder> builders;

  /// componentName -> new-style builder. Merged into `MiFactory` new builders.
  final Map<String, MiWidgetFactory> newBuilders;

  /// `pageLayout` typeValue -> layout widget factory (used by `PageLayout`).
  final Map<String, MiPageLayoutFactory> pageLayouts;

  /// `CubitHelper` key (a `feature` value or a layout `component` name)
  /// -> lazy cubit factory.
  final Map<String, MiCubitFactory> cubits;

  /// Chat `messageType` -> componentName resolved through `MiFactory`.
  final Map<String, String> messageTypes;

  /// Chat card `messageType` -> componentName (used by `ChatMessageCardBuilder`).
  final Map<String, String> cardTypes;

  /// Extra chat builders merged into `ChatCubit.getAdditionalBuilders()`.
  final Map<String, IMiWidgetBuilder> chatBuilders;

  /// Item type -> widget builder for items inside a chat collapsible group.
  /// Known key: `product`.
  final Map<String, MiGroupItemBuilder> groupItemBuilders;

  /// Notified by `AppBloc` on authenticate / unauthenticate.
  final List<IAppLifecycleHook> lifecycleHooks;

  /// Optional overlay shown by `MapPageLayout` when no location is shared.
  final MiMapOverlayBuilder? mapNoLocationOverlay;

  /// Free-form string settings read through `MiExtensionRegistry.setting()`.
  /// mEye ships no defaults: a missing setting means "feature off".
  /// Known keys: `chat.defaultSenderAvatarUrl`, `chat.imageBaseUrl`,
  /// `chat.brandSenderName`, `chat.botPageUrl` (page opened by the chat
  /// send-to-bot button; the button is hidden when unset).
  final Map<String, String> settings;

  const MiExtension({
    this.actions = const {},
    this.builders = const {},
    this.newBuilders = const {},
    this.pageLayouts = const {},
    this.cubits = const {},
    this.messageTypes = const {},
    this.cardTypes = const {},
    this.chatBuilders = const {},
    this.groupItemBuilders = const {},
    this.lifecycleHooks = const [],
    this.mapNoLocationOverlay,
    this.settings = const {},
  });

  /// Combines two extensions. Maps are unioned (entries of [other] win);
  /// lifecycle hooks are concatenated.
  MiExtension merge(MiExtension other) => MiExtension(
        actions: {...actions, ...other.actions},
        builders: {...builders, ...other.builders},
        newBuilders: {...newBuilders, ...other.newBuilders},
        pageLayouts: {...pageLayouts, ...other.pageLayouts},
        cubits: {...cubits, ...other.cubits},
        messageTypes: {...messageTypes, ...other.messageTypes},
        cardTypes: {...cardTypes, ...other.cardTypes},
        chatBuilders: {...chatBuilders, ...other.chatBuilders},
        groupItemBuilders: {...groupItemBuilders, ...other.groupItemBuilders},
        lifecycleHooks: [...lifecycleHooks, ...other.lifecycleHooks],
        mapNoLocationOverlay:
            other.mapNoLocationOverlay ?? mapNoLocationOverlay,
        settings: {...settings, ...other.settings},
      );
}
