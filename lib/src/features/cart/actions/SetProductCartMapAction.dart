import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SetProductCartMapAction extends MiAction {
  static const String actionType = 'cartAction_setProductCartMap';

  const SetProductCartMapAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String? cartItemsBaseDataKey = getValue(
      key: "\${cart.cartItemsBaseDataKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (cartItemsBaseDataKey != null) {
      Map productCartMap = {};
      List cartItems = getValue(
            key: "\${cart.baseData.$cartItemsBaseDataKey}",
            data: data,
            widgetArgs: {},
            cubit: cubit,
          ) ??
          [];
      String? productIdKey = getValue(
        key: "\${cart.productIdKey}",
        cubit: cubit,
        data: data,
        widgetArgs: {},
      );
      for (var cartItem in cartItems) {
        productCartMap[cartItem[productIdKey]] = cartItem;
      }
      updateValue(
        key: "\${cart.productCartMap}",
        value: productCartMap,
        data: data,
        widgetArgs: {},
      );
    }
    return data;
  }
}
