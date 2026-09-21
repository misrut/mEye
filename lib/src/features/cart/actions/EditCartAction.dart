import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class EditCartAction extends MiAction {
  static const String actionType = 'cartAction_editCart';

  const EditCartAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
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
