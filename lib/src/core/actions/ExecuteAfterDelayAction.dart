import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ExecuteAfterDelayAction extends MiAction {
  static const String actionType = 'executeAfterDelay';

  const ExecuteAfterDelayAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    int? delay = resolve(action['delay'], cubit, data, widgetArgs);
    if (delay != null && action['action'] != null) {
      Future.delayed(Duration(milliseconds: delay)).then((value) {
        cubit.invokeAction(
            action: action['action'], widgetArgs: widgetArgs, stateData: data);
      });
    }
    return data;
  }
}
