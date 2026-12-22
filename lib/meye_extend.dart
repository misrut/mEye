/// Extension API of mEye: the symbols an external package (e.g. an app-domain
/// package) needs in order to plug components, actions, page layouts, cubits
/// and chat message types into mEye through `MiExtension`.
///
/// Import `package:meye/meye.dart` for the public app API and this library
/// for extension work. Do not import `package:meye/src/...` directly.
library;

// Extension contract
export 'src/core/extension/IAppLifecycleHook.dart';
export 'src/core/extension/MiExtension.dart';
export 'src/core/extension/MiExtensionRegistry.dart';
export 'src/core/config/MiDataKeys.dart';

// Dispatch internals
export 'src/core/MiFactory.dart';
export 'src/core/uiComponents/IMiWidgetBuilder.dart';
export 'src/core/uiComponents/PageLayout/PageLayout.dart';
export 'src/core/models/ParamDeprecated.dart';

// Base widgets
export 'src/core/uiComponents/MiStatefulWidgetOld.dart';
export 'src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
export 'src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

// Components commonly composed by domain widgets
export 'src/core/uiComponents/MiText/MiText.dart';
export 'src/core/uiComponents/MiButton/MiButton.dart';
export 'src/core/uiComponents/MiIcon/MiIcon.dart';
export 'src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart';

// Helpers / utils
export 'src/core/helpers/AlignmentHelper.dart';
export 'src/core/helpers/DoubleHelper.dart';
export 'src/core/helpers/EdgeInsetsHelper.dart';
export 'src/core/utils/ImageUploadUtil.dart';

// Map
export 'src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';

// Chat engine (generic part)
export 'src/features/chat/cubit/ChatCubit.dart';
export 'src/features/chat/helpers/ChatMessageCardHelper.dart';
export 'src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';
export 'src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';
export 'src/features/chat/ui/messages/Message/Message.dart';
