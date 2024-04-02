import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class SetTextFieldAction extends MiAction {
  static const String actionType = 'setTextField';

  const SetTextFieldAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    Map props = {
      "label": action['label'],
      "value": action['value'],
      "validationRegex": action['validationRegex'],
      "validationMessage": action['validationMessage'],
      "nextAction": action['nextAction'],
    };
    DataUtil.updateValue(
      key: "\${${ChatCubit.textFieldPropsKey}}",
      value: props,
      data: data,
      extraArgs: widgetArgs,
    );
    return data;
  }
}
