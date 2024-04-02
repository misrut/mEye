import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class UpdateCartAction extends MiAction {
  static const String actionType = 'cartAction_update';

  const UpdateCartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic updateAction = getValue(
      key: "\${cart.update}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    data = await cubit.resolveAction(
      action: updateAction,
      data: data,
      widgetArgs: {},
    );
    return data;
  }
}
