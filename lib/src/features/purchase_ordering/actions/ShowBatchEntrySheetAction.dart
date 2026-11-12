import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:meye/src/features/purchase_ordering/ui/BatchEntrySheet.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ShowBatchEntrySheetAction extends MiAction {
  static const String actionType = 'purchaseCartAction_showBatchEntry';

  const ShowBatchEntrySheetAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    Map product = Map.from(action['product'] ?? {});
    if (product.isEmpty) return data;

    dynamic itemId = product['ITEM_ID'] ?? product['CUST_ORDER_DETAIL_ITEM_ID'];
    if (itemId == null) return data;

    Map productCartMap = Map.from(
      cubit.getData(key: "\${cart.productCartMap}", widgetArgs: {}) ?? {},
    );

    String? existingCartLineKey = action['cartLineKey'] ??
        product[CartLineKeyUtil.cartLineKeyField] ??
        product['cartLineKey'];

    Map? existingEntry;
    if (existingCartLineKey != null && productCartMap.containsKey(existingCartLineKey)) {
      existingEntry = Map.from(productCartMap[existingCartLineKey]);
    } else {
      for (var entry in productCartMap.values) {
        if (entry is Map) {
          dynamic entryItemId = entry['CUST_ORDER_DETAIL_ITEM_ID'] ?? entry['ITEM_ID'];
          if ('$entryItemId' == '$itemId') {
            existingEntry = Map.from(entry);
            existingCartLineKey = entry[CartLineKeyUtil.cartLineKeyField] ?? entry['cartLineKey'];
            break;
          }
        }
      }
    }

    final String? prefillBatchCode = action['initialBatchCode'] ??
        existingEntry?['CUST_ORDER_DETAIL_BATCH_CODE'] ??
        product['CUST_ORDER_DETAIL_BATCH_CODE'] ??
        product['BATCH_CODE'];
    final int? prefillQty = action['initialQuantity'] ??
        int.tryParse('${existingEntry?['CUST_ORDER_DETAIL_QTY'] ?? product['CUST_ORDER_DETAIL_QTY'] ?? product['qty'] ?? ''}');
    final String? prefillExpiry = action['initialExpiryDate'] ??
        existingEntry?['CUST_ORDER_DETAIL_EXPIRY_DATE'] ??
        product['CUST_ORDER_DETAIL_EXPIRY_DATE'] ??
        product['EXPIRY_DATE'] ??
        product['expiry'];

    final String? oldKey = existingCartLineKey;
    // Batches off (setting inventory.track_batches): no batch code / expiry; stock lands on the item's DEFAULT batch.
    final bool showBatchFields = cubit.getData(
          key: "\${global.user.MY_PRIVILEGES.SETTINGS.inventory.track_batches}",
          widgetArgs: {},
        ) ==
        true;

    WoltModalSheet.show(
      context: cubit.context,
      pageListBuilder: (context) => [
        WoltModalSheetPage(
          hasTopBarLayer: false,
          child: BatchEntrySheet(
            componentConfig: ComponentConfig(
              cubit: cubit,
              widgetArgs: widgetArgs,
            ),
            product: existingEntry ?? product,
            initialBatchCode: prefillBatchCode,
            initialQuantity: prefillQty,
            initialExpiryDate: prefillExpiry,
            oldCartLineKey: oldKey,
            showBatchFields: showBatchFields,
            onConfirmSelection: (String batchCode, int quantity, String? expiryDate) async {
              String cartLineKey = '${itemId}_b_${batchCode.replaceAll(' ', '_')}';

              dynamic itemName = product['ITEM_NAME'] ?? product['CUST_ORDER_DETAIL_ITEM_NAME'] ?? existingEntry?['ITEM_NAME'];
              dynamic itemPrice = product['ITEM_PRICE'] ?? product['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? existingEntry?['ITEM_PRICE'] ?? 0;
              dynamic itemCode = product['ITEM_CODE'] ?? product['CUST_ORDER_DETAIL_ITEM_CODE'] ?? existingEntry?['ITEM_CODE'] ?? '';

              Map enrichedProduct = Map.from(existingEntry ?? product)
                ..['ITEM_ID'] = itemId
                ..['ITEM_NAME'] = itemName
                ..['ITEM_CODE'] = itemCode
                ..['ITEM_PRICE'] = itemPrice
                ..['QTY'] = quantity
                ..['BATCH_CODE'] = batchCode
                ..['EXPIRY_DATE'] = expiryDate
                ..['CUST_ORDER_DETAIL_ITEM_ID'] = itemId
                ..['CUST_ORDER_DETAIL_ITEM_NAME'] = itemName
                ..['CUST_ORDER_DETAIL_ITEM_CODE'] = itemCode
                ..['CUST_ORDER_DETAIL_ITEM_PRICE'] = itemPrice
                ..['CUST_ORDER_DETAIL_BATCH_CODE'] = batchCode
                ..['CUST_ORDER_DETAIL_QTY'] = quantity
                ..['CUST_ORDER_DETAIL_EXPIRY_DATE'] = expiryDate
                ..[CartLineKeyUtil.cartLineKeyField] = cartLineKey;

              await cubit.invokeAction(
                action: {
                  "actionType": "purchaseCartAction_addBatchEntry",
                  "product": enrichedProduct,
                  "cartLineKey": cartLineKey,
                  "oldCartLineKey": oldKey,
                  "quantity": quantity,
                },
                widgetArgs: widgetArgs ?? {},
              );
            },
          ),
        ),
      ],
    );

    return data;
  }
}
