import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class UpdateDataAction extends MiAction {
  static const String actionType = 'updateData';

  const UpdateDataAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    dynamic resolvedValue = resolve(
      action['value'],
      cubit,
      data,
      widgetArgs,
      deep: true,
      canReturnNull: true,
    );
    if (action['keyInRoot'] == true) {
      updateValue(
        key: action['key'],
        value: resolvedValue,
        data: data,
        widgetArgs: {},
      );
    } else {
      updateValue(
        key: action['key'],
        value: resolvedValue,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return data;
  }
}
