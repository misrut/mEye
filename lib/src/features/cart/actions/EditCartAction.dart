import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class EditCartAction extends MiAction {
  static const String actionType = 'cartAction_editCart';

  const EditCartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    updateValue(
      key: "\${cart.editable}",
      value: true,
      data: data,
      widgetArgs: {},
    );
    return data;
  }
}
