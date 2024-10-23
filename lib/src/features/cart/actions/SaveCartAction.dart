import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SaveCartAction extends MiAction {
  static const String actionType = 'cartAction_saveCart';

  const SaveCartAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    data = await cubit.resolveAction(
      action: {
        "actionType": "cartAction",
        "actionName": "review",
      },
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
