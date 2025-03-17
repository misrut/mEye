import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class MathAction extends MiAction {
  static const String actionType = 'math';

  const MathAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    int operand1 = resolve(action['operand1'], cubit, data, widgetArgs,
            canReturnNull: true) ??
        0;
    int operand2 = resolve(action['operand1'], cubit, data, widgetArgs);
    switch (action['operation']) {
      case 'increment':
        cubit.updateData(
          key: action['operand1'],
          value: operand1++,
          widgetArgs: widgetArgs,
        );
    }
    return data;
  }
}
