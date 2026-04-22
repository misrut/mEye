import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'dart:convert';

class SetProductCartMapAction extends MiAction {
  static const String actionType = 'cartAction_setProductCartMap';

  const SetProductCartMapAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? cartItemsBaseDataKey = getValue(
      key: "\${cart.cartItemsBaseDataKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (cartItemsBaseDataKey != null) {
      Map productCartMap = {};
      List cartItems =
          getValue(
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
        dynamic cartLineKey = cartItem[CartLineKeyUtil.cartLineKeyField];
        if (cartLineKey == null &&
            cartItem['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] != null) {
          dynamic selectedOptions =
              cartItem['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
          if (selectedOptions is String && selectedOptions.isNotEmpty) {
            try {
              selectedOptions = jsonDecode(selectedOptions);
            } catch (_) {}
          }
          List selections = (selectedOptions is Map)
              ? (selectedOptions['SELECTIONS'] ?? [])
              : [];
          List optionIds = selections
              .whereType<Map>()
              .map((e) => e['OPTION_ID'])
              .where((id) => id != null)
              .toList();
          if (optionIds.isNotEmpty) {
            dynamic itemId = cartItem[productIdKey];
            cartLineKey = CartLineKeyUtil.build(
              itemId: itemId,
              optionIds: optionIds,
            );
            cartItem[CartLineKeyUtil.cartLineKeyField] = cartLineKey;
          }
        }
        dynamic key = cartLineKey ?? cartItem[productIdKey];
        productCartMap[key] = cartItem;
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
