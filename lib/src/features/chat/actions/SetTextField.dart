import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class SetTextFieldAction extends MiAction {
  static const String actionType = 'setTextField';

  const SetTextFieldAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    Map props = {
      "label": action['label'],
      "value": action['value'],
      "validationRegex": action['validationRegex'],
      "validationMessage": action['validationMessage'],
      "nextAction": action['nextAction'],
      "focus": action['focus'],
    };
    if (action['focus'] == true) {
      Future.delayed(const Duration(milliseconds: 600)).then((_) {
        (cubit as ChatCubit).focusNode.requestFocus();
        Future.delayed(const Duration(milliseconds: 1000)).then((_) {
          cubit.scrollToBottom();
        });
      });
    }
    DataUtil.updateValue(
      key: "\${${ChatCubit.textFieldPropsKey}}",
      value: props,
      data: data,
      extraArgs: widgetArgs,
    );
    return data;
  }
}
