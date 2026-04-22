class CartLineKeyUtil {
  static const String cartLineKeyField = 'CUST_ORDER_DETAIL_CART_LINE_KEY';

  const CartLineKeyUtil._();

  static String build({
    required dynamic itemId,
    required List<dynamic> optionIds,
  }) {
    List<int> parsedOptionIds =
        optionIds
            .map((id) => int.tryParse('$id'))
            .where((id) => id != null)
            .cast<int>()
            .toList()
          ..sort();
    return '${itemId}_${parsedOptionIds.join('_')}';
  }

  static String? fromCartEntry(Map entry) {
    dynamic key = entry[cartLineKeyField];
    if (key == null || '$key'.isEmpty) {
      return null;
    }
    return '$key';
  }

  static List<Map> entriesForItem({
    required Map productCartMap,
    required dynamic itemId,
    required String productIdKey,
  }) {
    return productCartMap.values.whereType<Map>().where((entry) {
      dynamic lineKey = entry[cartLineKeyField];
      if (lineKey != null && '$lineKey'.startsWith('${itemId}_')) {
        return true;
      }
      if (entry[productIdKey] == itemId) {
        return true;
      }
      // Normalized order lines use CUST_ORDER_DETAIL_ITEM_ID; menu cards use ITEM_ID.
      if (entry['CUST_ORDER_DETAIL_ITEM_ID'] == itemId) {
        return true;
      }
      return false;
    }).toList();
  }
}
