import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/cart/utils/CartUtil.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';

class IncrementCartAction extends MiAction {
  static const String actionType = 'cartAction_increment';

  const IncrementCartAction();

  /// Order/review math uses [CUST_ORDER_DETAIL_ITEM_PRICE], not nested COMPUTED_PRICE.
  /// [productKeyMapping] maps menu `ITEM_PRICE` onto that field, which would overwrite the
  /// options-computed unit price — apply this after the mapping pass.
  static void applyComputedUnitPriceFromOptions(Map updatedProduct, Map product) {
    final opts = product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
    if (opts is Map && opts['COMPUTED_PRICE'] != null) {
      updatedProduct['CUST_ORDER_DETAIL_ITEM_PRICE'] = opts['COMPUTED_PRICE'];
      return;
    }
    if (product['CUST_ORDER_DETAIL_ITEM_PRICE'] != null) {
      updatedProduct['CUST_ORDER_DETAIL_ITEM_PRICE'] =
          product['CUST_ORDER_DETAIL_ITEM_PRICE'];
    }
  }

  /// Returns [product] in cart-line shape. A product that already has [productIdKey]
  /// is an existing cart line (e.g. from the manage-items sheet or a restored order)
  /// and is copied as is; a menu product is translated through [productKeyMapping].
  static Map toCartLine(Map product, Map productKeyMapping, String productIdKey) {
    if (product[productIdKey] != null) {
      return Map.from(product);
    }
    Map line = {};
    product.forEach((key, value) {
      if (productKeyMapping[key] != null) {
        line[productKeyMapping[key]] = value;
      }
    });
    return line;
  }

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
      Map updatedProduct = toCartLine(product, productKeyMapping, productIdKey);
      if (updatedProduct['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] == null &&
          product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] != null) {
        updatedProduct['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] =
            product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
      }
      final dynamic batchIdVal = product['BATCH_ID'] ?? product['CUST_ORDER_DETAIL_BATCH_ID'];
      if (batchIdVal != null) {
        updatedProduct['CUST_ORDER_DETAIL_BATCH_ID'] = batchIdVal;
      }
      final dynamic batchCodeVal = product['BATCH_CODE'] ?? product['CUST_ORDER_DETAIL_BATCH_CODE'];
      if (batchCodeVal != null) {
        updatedProduct['CUST_ORDER_DETAIL_BATCH_CODE'] = batchCodeVal;
      }
      applyComputedUnitPriceFromOptions(updatedProduct, product);
      updatedProduct[CartLineKeyUtil.cartLineKeyField] = cartLineKey;
      int quantity =
          int.tryParse(
            '${productCartMap[cartLineKey]?[productQuantityKey] ?? 0}',
          ) ??
          0;
      quantity += 1;
      updatedProduct[productQuantityKey] = quantity;
      productCartMap[cartLineKey] = updatedProduct;
      updateValue(
        key: "\${cart.productCartMap}",
        value: productCartMap,
        data: data,
        widgetArgs: {},
      );
      return CartUtil.persistCartAfterChange(
        cubit,
        data,
        widgetArgs: widgetArgs,
      );
    }
    Map updatedProduct = toCartLine(product, productKeyMapping, productIdKey);
    // Without an item id the line would be saved as a nameless "null" item.
    if (updatedProduct[productIdKey] == null) {
      return data;
    }
    final dynamic batchIdVal = product['BATCH_ID'] ?? product['CUST_ORDER_DETAIL_BATCH_ID'];
    if (batchIdVal != null) {
      updatedProduct['CUST_ORDER_DETAIL_BATCH_ID'] = batchIdVal;
    }
    final dynamic batchCodeVal = product['BATCH_CODE'] ?? product['CUST_ORDER_DETAIL_BATCH_CODE'];
    if (batchCodeVal != null) {
      updatedProduct['CUST_ORDER_DETAIL_BATCH_CODE'] = batchCodeVal;
    }
    applyComputedUnitPriceFromOptions(updatedProduct, product);
    int quantity = 0;
    if (productCartMap[updatedProduct[productIdKey]] != null) {
      quantity =
          productCartMap[updatedProduct[productIdKey]][productQuantityKey];
    }
    quantity += 1;
    updatedProduct[productQuantityKey] = quantity;
    productCartMap[updatedProduct[productIdKey]] = updatedProduct;
    updateValue(
      key: "\${cart.productCartMap}",
      value: productCartMap,
      data: data,
      widgetArgs: {},
    );
    return CartUtil.persistCartAfterChange(
      cubit,
      data,
      widgetArgs: widgetArgs,
    );
  }
}
