import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/cart/actions/CreateCartAction.dart';
import 'package:meye/src/features/cart/actions/SetCartItemsAction.dart';
import 'package:meye/src/features/cart/actions/UpdateCartAction.dart';

class CartUtil {
  const CartUtil._();

  static bool isCartEnabled(MiCubit cubit) {
    return cubit.getData(key: "\${cart.enabled}", widgetArgs: null) == true;
  }

  static bool persistOnChange(MiCubit cubit) {
    final value =
        cubit.getData(key: "\${cart.persistOnChange}", widgetArgs: null);
    if (value == false) {
      return false;
    }
    return true;
  }

  static void syncOrderBaseData(MiCubit cubit, {String source = 'cartBaseData'}) {
    final order = cubit.getData(key: "\${$source}", widgetArgs: null);
    if (order is Map) {
      cubit.updateData(key: "\${cart.baseData}", value: order, widgetArgs: null);
    }
  }

  static void mirrorCartBaseData(MiCubit cubit) {
    final base = cubit.getData(key: "\${cart.baseData}", widgetArgs: null);
    if (base is Map) {
      cubit.updateData(key: "\${cartBaseData}", value: base, widgetArgs: null);
    }
  }

  static Future<Map> flushCartToOrderBase(
    MiCubit cubit,
    Map data, {
    Map? widgetArgs,
  }) async {
    data = await cubit.resolveAction(
      action: {"actionType": SetCartItemsAction.actionType},
      data: data,
      widgetArgs: widgetArgs,
    );
    mirrorCartBaseData(cubit);
    return data;
  }

  static Future<Map> persistCartAfterChange(
    MiCubit cubit,
    Map data, {
    Map? widgetArgs,
  }) async {
    data = await flushCartToOrderBase(cubit, data, widgetArgs: widgetArgs);
    if (!persistOnChange(cubit)) {
      return data;
    }
    final orderId = cubit.getData(
      key: "\${cart.baseData.CUST_ORDER_ID}",
      widgetArgs: null,
    );
    if (orderId == null) {
      return cubit.resolveAction(
        action: {"actionType": CreateCartAction.actionType},
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return cubit.resolveAction(
      action: {"actionType": UpdateCartAction.actionType},
      data: data,
      widgetArgs: widgetArgs,
    );
  }
}
