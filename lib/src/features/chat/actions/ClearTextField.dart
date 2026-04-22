import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';

class ClearTextFieldAction extends MiAction {
  static const String actionType = 'clearTextField';

  const ClearTextFieldAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    updateValue(
      key: "\${${ChatCubit.textFieldPropsKey}}",
      value: {
        "label": "Message",
        "value": "\${message}",
        "validationRegex": null,
        "validationMessage": null,
        "nextAction": null,
      },
      data: data,
      widgetArgs: {},
    );
    return data;
  }
}
