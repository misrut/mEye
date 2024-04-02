import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class CartAction extends MiAction {
  static const String actionType = 'cartAction';

  const CartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String? actionName = resolve(action['actionName'], cubit, data, widgetArgs);
    Map<String, dynamic> newAction = Map<String, dynamic>.from(action);
    newAction.remove('actionName');
    newAction['actionType'] = "cartAction_$actionName";
    data = await cubit.resolveAction(
      action: newAction,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
