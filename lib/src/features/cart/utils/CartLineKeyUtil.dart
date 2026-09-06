class CartLineKeyUtil {
  static const String cartLineKeyField = 'CUST_ORDER_DETAIL_CART_LINE_KEY';

  const CartLineKeyUtil._();

  static String build({
    required dynamic itemId,
    required List<dynamic> optionIds,
    dynamic batchId,
  }) {
    List<int> parsedOptionIds =
        optionIds
            .map((id) => int.tryParse('$id'))
            .where((id) => id != null)
            .cast<int>()
            .toList()
          ..sort();
    String baseKey = '${itemId}_${parsedOptionIds.join('_')}';
    if (batchId != null && '$batchId'.isNotEmpty) {
      baseKey += '_b$batchId';
    }
    return baseKey;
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
      if (entry[productIdKey] != null && '${entry[productIdKey]}' == '$itemId') {
        return true;
      }
      if (entry['CUST_ORDER_DETAIL_ITEM_ID'] != null && '${entry['CUST_ORDER_DETAIL_ITEM_ID']}' == '$itemId') {
        return true;
      }
      return false;
    }).toList();
  }
}
