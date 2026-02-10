import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class UpdateTextFieldValueAction extends MiAction {
  static const String actionType = "updateTextFieldValue";
  const UpdateTextFieldValueAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    final value = DataUtil.getValue(
      key: action['value'],
      data: data,
      extraArgs: widgetArgs,
      context: cubit.context,
    );

    if (cubit is ChatCubit) {
      // Set text value directly on the controller
      cubit.chatController.text = value?.toString() ?? '';
    }

    // if (action['controllerKey'] != null) {
    //   // Set text value directly on the controller
    //   cubit.textFieldControllers[action['controllerKey']]?.text =
    //       value?.toString() ?? '';
    // }

    if (action['key'] != null) {
      String textFieldKey = cubit.getTextFieldKey(
        key: action['key'],
        widgetArgs: widgetArgs,
      );
      if (cubit.textFieldControllers.containsKey(textFieldKey)) {
        updateValue(
          key: action['key'],
          value: value?.toString() ?? '',
          data: data,
          widgetArgs: widgetArgs,
        );
        cubit.textFieldControllers[textFieldKey]?.text =
            value?.toString() ?? '';
      }
    }

    return data;
  }
}
