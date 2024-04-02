import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ReviewCartAction extends MiAction {
  static const String actionType = 'cartAction_review';

  const ReviewCartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    var created = getValue(
        key: "\${cart.created}", cubit: cubit, data: data, widgetArgs: {});
    if (created != true) {
      while (created != true) {
        await Future.delayed(const Duration(seconds: 1));
        created = getValue(
            key: "\${cart.created}", cubit: cubit, data: data, widgetArgs: {});
      }
    }
    dynamic reviewAction = getValue(
      key: "\${cart.review}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    data = await cubit.resolveAction(
      action: reviewAction,
      data: data,
      widgetArgs: widgetArgs,
    );
    updateValue(
      key: "\${cart.editable}",
      value: false,
      data: data,
      widgetArgs: {},
    );
    return data;
  }
}
