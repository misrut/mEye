import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ExecuteJsonAction extends MiAction {
  static const String actionType = 'executeJson';

  const ExecuteJsonAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    dynamic actionJson = getValue(
      key: action["json"],
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    data = await cubit.resolveAction(
      action: actionJson,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}