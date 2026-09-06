import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/cart/ui/BatchSelectionSheet/BatchSelectionSheet.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ShowBatchSelectionSheetAction extends MiAction {
  static const String actionType = 'cartAction_showBatchSelection';

  const ShowBatchSelectionSheetAction();

  Future<List<Map>?> _fetchBatchesForItem({
    required MiCubit cubit,
    required dynamic itemId,
    required Map? widgetArgs,
    Map? product,
  }) async {
    final rootArgs = widgetArgs ?? {};
    final buildContext = cubit.context;

    Map runtimeData = Map.from(cubit.state.data);

    dynamic resolveValue(List<String> keys, {Map? map}) {
      for (String k in keys) {
        if (map != null && map[k] != null && map[k].toString().isNotEmpty) {
          return map[k];
        }
        var val = cubit.getData(key: "\${$k}", widgetArgs: rootArgs);
        if (val != null && val.toString().isNotEmpty) {
          return val;
        }
      }
      return null;
    }

    dynamic orgId = resolveValue([
      "global.user.ORGANIZATION_ID",
      "global.user.organization_id",
      "ORGANIZATION_ID",
      "organization_id",
    ], map: product);

    dynamic merchId = resolveValue([
      "global.user.MERCH_ID",
      "global.user.app_merchant_id",
      "MERCH_ID",
      "app_merchant_id",
    ], map: product);

    dynamic userId = resolveValue([
      "global.user.USER_ID",
      "global.user.user_id",
      "USER_ID",
      "user_id",
    ], map: product);

    Map? accessInfo;
    var cachedAccess = cubit.getData(key: "\${INVENTORY_ACCESS}", widgetArgs: rootArgs) ??
        cubit.getData(key: "\${root.INVENTORY_ACCESS}", widgetArgs: rootArgs);

    if (cachedAccess is Map && cachedAccess['org_role'] != null) {
      accessInfo = cachedAccess;
    } else {
      final resolveAccessAction = {
        "actionType": "apiCall",
        "stateKey": "\${INVENTORY_ACCESS}",
        "innerKey": "\${DATA}",
        "path": "/gl",
        "apiWorkflow": "merchant",
        "apiAction": "resolveInventoryAccess",
        "data": {
          "organization_id": orgId,
          "app_merchant_id": merchId,
          "app_user_id": userId,
        }
      };

      runtimeData = await cubit.resolveAction(
        action: resolveAccessAction,
        data: runtimeData,
        widgetArgs: rootArgs,
      );

      if (runtimeData['INVENTORY_ACCESS'] is Map) {
        accessInfo = runtimeData['INVENTORY_ACCESS'] as Map;
      } else {
        // ignore: use_build_context_synchronously
        var val = DataUtil.getValue(
          key: "\${INVENTORY_ACCESS}",
          data: runtimeData,
          extraArgs: rootArgs,
          context: buildContext,
        );
        if (val is Map) accessInfo = val;
      }
    }

    final fetchAction = {
      "actionType": "apiCall",
      "stateKey": "\${BATCH_LIST_RESP}",
      "innerKey": "\${DATA.ITEMS}",
      "path": "/gl",
      "apiWorkflow": "inventory",
      "apiAction": "getBatchesByMenuItem",
      "data": {
        "menu_item_id": itemId,
        "organization_id": orgId,
        "app_merchant_id": merchId,
        if (accessInfo != null) "org_role": accessInfo['org_role'],
        if (accessInfo != null) "merchant_inventory_role": accessInfo['merchant_inventory_role'],
        if (accessInfo != null) "merchant_inventory_enabled": accessInfo['merchant_inventory_enabled'],
      }
    };

    runtimeData = await cubit.resolveAction(
      action: fetchAction,
      data: runtimeData,
      widgetArgs: rootArgs,
    );

    dynamic rawData = runtimeData['BATCH_LIST_RESP'];
    // ignore: use_build_context_synchronously
    rawData ??= DataUtil.getValue(
      key: "\${BATCH_LIST_RESP}",
      data: runtimeData,
      extraArgs: rootArgs,
      context: buildContext,
    );

    if (rawData is List) {
      return rawData.whereType<Map>().toList();
    }
    if (rawData is Map) {
      if (rawData['ITEMS'] is List) {
        return (rawData['ITEMS'] as List).whereType<Map>().toList();
      }
      if (rawData['DATA'] is Map && rawData['DATA']['ITEMS'] is List) {
        return (rawData['DATA']['ITEMS'] as List).whereType<Map>().toList();
      }
      if (rawData['DATA'] is List) {
        return (rawData['DATA'] as List).whereType<Map>().toList();
      }
    }
    return null;
  }

  Future<void> _commitBatchIncrement({
    required MiCubit cubit,
    required Map product,
    required Map selectedBatch,
    required int quantity,
    required Map? widgetArgs,
  }) async {
    final dynamic rawBatchId = selectedBatch['batch_id'] ?? selectedBatch['BATCH_ID'];
    final int batchId = int.tryParse('$rawBatchId') ?? 0;
    final String batchCode = '${selectedBatch['batch_code'] ?? selectedBatch['BATCH_CODE'] ?? ''}';

    Map? existingOptions = product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] is Map &&
            (product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] as Map).isNotEmpty
        ? Map.from(product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'])
        : null;
    List selectionRows = existingOptions?['SELECTIONS'] ?? [];
    List optionIds = selectionRows.map((row) => row['OPTION_ID']).where((id) => id != null).toList();
    dynamic itemId = product['ITEM_ID'] ?? product['CUST_ORDER_DETAIL_ITEM_ID'];

    String cartLineKey = CartLineKeyUtil.build(
      itemId: itemId,
      optionIds: optionIds,
      batchId: batchId,
    );

    Map enrichedProduct = Map.from(product)
      ..['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] = existingOptions
      ..['CUST_ORDER_DETAIL_BATCH_ID'] = batchId
      ..['CUST_ORDER_DETAIL_BATCH_CODE'] = batchCode
      ..[CartLineKeyUtil.cartLineKeyField] = cartLineKey;

    for (int i = 0; i < quantity; i++) {
      await cubit.invokeAction(
        action: {
          "actionType": "cartAction",
          "actionName": "increment",
          "product": enrichedProduct,
          "cartLineKey": cartLineKey,
        },
        widgetArgs: widgetArgs ?? {},
      );
    }
  }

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

    WoltModalSheet.show(
      context: cubit.context,
      pageListBuilder: (context) => [
        WoltModalSheetPage(
          hasTopBarLayer: false,
          child: BatchSelectionSheet(
            componentConfig: ComponentConfig(
              cubit: cubit,
              widgetArgs: widgetArgs,
            ),
            product: product,
            loadBatches: () => _fetchBatchesForItem(
              cubit: cubit,
              itemId: itemId,
              widgetArgs: widgetArgs,
              product: product,
            ),
            onConfirmSelection: (selectedBatch, quantity) async {
              await _commitBatchIncrement(
                cubit: cubit,
                product: product,
                selectedBatch: selectedBatch,
                quantity: quantity,
                widgetArgs: widgetArgs,
              );
            },
          ),
        ),
      ],
    );

    return data;
  }
}
