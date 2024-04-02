import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SetCartItemsAction extends MiAction {
  static const String actionType = 'cartAction_setCartItems';

  const SetCartItemsAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    Map? productCartMap = getValue(
      key: "\${cart.productCartMap}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    String? cartItemsBaseDataKey = getValue(
      key: "\${cart.cartItemsBaseDataKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (cartItemsBaseDataKey != null) {
      if (productCartMap != null && productCartMap.isNotEmpty) {
        updateValue(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          value: productCartMap.values.toList(),
          data: data,
          widgetArgs: {},
        );
      } else {
        updateValue(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          value: [],
          data: data,
          widgetArgs: {},
        );
      }
    }
    return data;
  }
}
