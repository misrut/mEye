import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class ClearChatImagesAction extends MiAction {
  static const String actionType = 'clearChatImages';

  const ClearChatImagesAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Get the storage key from action, default to CHAT_UPLOADED_IMAGES
    String storageKey = action['storageKey'] ?? '\${CHAT_UPLOADED_IMAGES}';
    
    // Use widgetArgs from execute parameter (passed from invokeAction)
    // This ensures we use the same widgetArgs scope where images were stored
    // Always clear images, even if empty, to ensure UI updates
    DataUtil.updateValue(
      key: storageKey,
      value: [],
      data: data,
      extraArgs: widgetArgs,
    );
    
    // Also clear from default location as a fallback (in case images were stored with default key)
    // This ensures images are cleared even if storageKey doesn't match
    if (storageKey != '\${CHAT_UPLOADED_IMAGES}') {
      DataUtil.updateValue(
        key: '\${CHAT_UPLOADED_IMAGES}',
        value: [],
        data: data,
        extraArgs: widgetArgs,
      );
    }
    
    return data;
  }
}

