import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/cart/actions/SetCartItemsAction.dart';
import 'package:meye/src/features/cart/actions/UpdateCartAction.dart';

class DecrementCartAction extends MiAction {
  static const String actionType = 'cartAction_decrement';

  const DecrementCartAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    Map? product = action['product'];
    String? cartLineKey = action['cartLineKey'];
    Map productCartMap =
        getValue(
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
    if (cartLineKey != null && cartLineKey.isNotEmpty) {
      int quantity =
          int.tryParse('${productCartMap[cartLineKey]?[productQuantityKey]}') ??
          0;
      if (quantity <= 0) {
        return data;
      }
      quantity -= 1;
      if (quantity != 0) {
        Map updatedProduct = Map.from(productCartMap[cartLineKey] ?? product);
        updatedProduct[productQuantityKey] = quantity;
        productCartMap[cartLineKey] = updatedProduct;
      } else {
        productCartMap.remove(cartLineKey);
      }
      updateValue(
        key: "\${cart.productCartMap}",
        value: productCartMap,
        data: data,
        widgetArgs: {},
      );
      data = await cubit.resolveAction(
        action: [
          {"actionType": SetCartItemsAction.actionType},
          {"actionType": UpdateCartAction.actionType},
        ],
        data: data,
        widgetArgs: widgetArgs,
      );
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
        {"actionType": SetCartItemsAction.actionType},
        {"actionType": UpdateCartAction.actionType},
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
