import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class SetCartItemsAction extends MiAction {
  static const String actionType = 'cartAction_setCartItems';

  const SetCartItemsAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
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
        final List sanitizedItems = productCartMap.values.map((item) {
          if (item is Map) {
            final Map sanitized = Map.from(item);
            final opts = sanitized['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
            if (opts is Map && opts.isEmpty) {
              sanitized['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] = null;
            }
            final dynamic bId = sanitized['CUST_ORDER_DETAIL_BATCH_ID'] ?? sanitized['BATCH_ID'];
            if (bId != null) {
              sanitized['CUST_ORDER_DETAIL_BATCH_ID'] = bId;
              sanitized.remove('BATCH_ID');
            }
            final dynamic bCode = sanitized['CUST_ORDER_DETAIL_BATCH_CODE'] ?? sanitized['BATCH_CODE'];
            if (bCode != null) {
              sanitized['CUST_ORDER_DETAIL_BATCH_CODE'] = bCode;
              sanitized.remove('BATCH_CODE');
            }
            return sanitized;
          }
          return item;
        }).toList();
        updateValue(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          value: sanitizedItems,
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
