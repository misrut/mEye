import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/features/cart/actions/SetCartItemsAction.dart';
import 'package:misrut_core/src/features/cart/actions/UpdateCartAction.dart';

class DecrementCartAction extends MiAction {
  static const String actionType = 'cartAction_decrement';

  const DecrementCartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    Map? product = action['product'];
    Map productCartMap = getValue(
          key: "\${cart.productCartMap}",
          cubit: cubit,
          data: data,
          widgetArgs: {},
        ) ??
        {};
    Map? productKeyMapping = getValue(
      key: "\${cart.productKeyMapping}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    String? productIdKey = getValue(
      key: "\${cart.productIdKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    String? productQuantityKey = getValue(
      key: "\${cart.productQuantityKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (product == null ||
        productKeyMapping == null ||
        productIdKey == null ||
        productQuantityKey == null) {
      return data;
    }
    Map updatedProduct = {};
    product.forEach((key, value) {
      if (productKeyMapping[key] != null) {
        updatedProduct[productKeyMapping[key]] = value;
      }
    });
    if (updatedProduct.isEmpty && product.containsKey(productIdKey)) {
      updatedProduct = product;
    }
    int quantity =
        productCartMap[updatedProduct[productIdKey]][productQuantityKey];
    quantity -= 1;
    if (quantity != 0) {
      updatedProduct[productQuantityKey] = quantity;
      productCartMap[updatedProduct[productIdKey]] = updatedProduct;
    } else {
      productCartMap.remove(updatedProduct[productIdKey]);
    }
    updateValue(
      key: "\${cart.productCartMap}",
      value: productCartMap,
      data: data,
      widgetArgs: {},
    );
    data = await cubit.resolveAction(
      action: [
        {
          "actionType": SetCartItemsAction.actionType,
        },
        {
          "actionType": UpdateCartAction.actionType,
        },
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
