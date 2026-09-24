import 'package:flutter/material.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/features/cart/ui/OptionsSheet/OptionsSheet.dart';
import 'package:meye/src/features/cart/ui/OptionsSheet/RepeatOrNewSheet.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ShowOptionsSheetAction extends MiAction {
  static const String actionType = 'cartAction_showOptions';

  const ShowOptionsSheetAction();

  Map<int, List<int>> _toSelectionMap(dynamic selectedOptions) {
    Map<int, List<int>> result = {};
    if (selectedOptions is! Map) return result;
    List selections = selectedOptions['SELECTIONS'] ?? [];
    for (Map selection in selections.whereType<Map>()) {
      int? groupId = int.tryParse('${selection['GROUP_ID']}');
      int? optionId = int.tryParse('${selection['OPTION_ID']}');
      if (groupId == null || optionId == null) continue;
      result[groupId] = [...(result[groupId] ?? []), optionId];
    }
    return result;
  }

  Future<void> _commitIncrement({
    required MiCubit cubit,
    required Map product,
    required String productIdKey,
    required String productQuantityKey,
    required Map<String, dynamic> selectionData,
    required String? preFilledCartLineKey,
    required Map? widgetArgs,
  }) async {
    List selectionRows = selectionData['selections'] ?? [];
    List optionIds = selectionRows
        .map((row) => row['OPTION_ID'])
        .where((id) => id != null)
        .toList();
    dynamic itemId = product[productIdKey] ?? product['ITEM_ID'];
    String cartLineKey =
        preFilledCartLineKey ??
        CartLineKeyUtil.build(itemId: itemId, optionIds: optionIds);
    Map selectedOptions = {
      "COMBINATION_ID": selectionData['combinationId'],
      "SELECTIONS": selectionRows,
      "VARIANT_PRICE": selectionData['variantPrice'],
      "ADDONS_TOTAL": selectionData['addonsTotal'],
      "COMPUTED_PRICE": selectionData['computedPrice'],
    };
    Map enrichedProduct = Map.from(product)
      ..[productQuantityKey] = 0
      ..['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] = selectedOptions
      ..['CUST_ORDER_DETAIL_ITEM_PRICE'] = selectionData['computedPrice']
      ..[CartLineKeyUtil.cartLineKeyField] = cartLineKey;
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

  Future<void> _commitIncrementBatch({
    required MiCubit cubit,
    required Map product,
    required String productIdKey,
    required String productQuantityKey,
    required Map<String, dynamic> selectionData,
    required String? preFilledCartLineKey,
    required Map? widgetArgs,
  }) async {
    final targetQty = (int.tryParse('${selectionData['quantity'] ?? 1}') ?? 1) <
            1
        ? 1
        : (int.tryParse('${selectionData['quantity'] ?? 1}') ?? 1);
    final cartLineKey = _resolveCartLineKey(
      product: product,
      productIdKey: productIdKey,
      selectionData: selectionData,
      preFilledCartLineKey: preFilledCartLineKey,
    );
    final currentQty = _currentLineQty(
      cubit: cubit,
      cartLineKey: cartLineKey,
      productQuantityKey: productQuantityKey,
      widgetArgs: widgetArgs,
    );
    final delta = targetQty - currentQty;
    if (delta == 0) return;

    if (delta > 0) {
      for (int i = 0; i < delta; i++) {
        await _commitIncrement(
          cubit: cubit,
          product: product,
          productIdKey: productIdKey,
          productQuantityKey: productQuantityKey,
          selectionData: selectionData,
          preFilledCartLineKey: preFilledCartLineKey,
          widgetArgs: widgetArgs,
        );
      }
      return;
    }

    for (int i = 0; i < -delta; i++) {
      await _decrementLine(
        cubit: cubit,
        product: product,
        cartLineKey: cartLineKey,
        widgetArgs: widgetArgs,
      );
    }
  }

  String _resolveCartLineKey({
    required Map product,
    required String productIdKey,
    required Map<String, dynamic> selectionData,
    required String? preFilledCartLineKey,
  }) {
    List selectionRows = selectionData['selections'] ?? [];
    List optionIds = selectionRows
        .map((row) => row['OPTION_ID'])
        .where((id) => id != null)
        .toList();
    dynamic itemId = product[productIdKey] ?? product['ITEM_ID'];
    return preFilledCartLineKey ??
        CartLineKeyUtil.build(itemId: itemId, optionIds: optionIds);
  }

  int _currentLineQty({
    required MiCubit cubit,
    required String cartLineKey,
    required String productQuantityKey,
    required Map? widgetArgs,
  }) {
    final rootArgs = widgetArgs ?? {};
    Map productCartMap = Map.from(
      cubit.getData(
            key: "\${root.cart.productCartMap}",
            widgetArgs: rootArgs,
          ) ??
          {},
    );
    dynamic line = productCartMap[cartLineKey];
    if (line is! Map) {
      for (final entry in productCartMap.entries) {
        if ('${entry.key}' == cartLineKey && entry.value is Map) {
          line = entry.value;
          break;
        }
      }
    }
    if (line is! Map) return 0;
    return int.tryParse('${line[productQuantityKey] ?? 0}') ?? 0;
  }

  Future<void> _decrementLine({
    required MiCubit cubit,
    required Map product,
    required String cartLineKey,
    required Map? widgetArgs,
  }) async {
    await cubit.invokeAction(
      action: {
        "actionType": "cartAction",
        "actionName": "decrement",
        "product": product,
        "cartLineKey": cartLineKey,
      },
      widgetArgs: widgetArgs ?? {},
    );
  }

  Future<void> _openOptionsSheet({
    required MiCubit cubit,
    required Map product,
    required dynamic itemId,
    required String productIdKey,
    required String productQuantityKey,
    Map<int, List<int>>? preFilledSelections,
    String? preFilledCartLineKey,
    Map? widgetArgs,
  }) async {
    final Map? resolvedWidgetArgs = widgetArgs;
    WoltModalSheet.show(
      context: cubit.context,
      pageListBuilder: (context) {
        return [
          WoltModalSheetPage(
            hasTopBarLayer: false,
            child: OptionsSheet(
              componentConfig: ComponentConfig(
                cubit: cubit,
                widgetArgs: resolvedWidgetArgs,
              ),
              product: product,
              preFilledSelections: preFilledSelections,
              preFilledCartLineKey: preFilledCartLineKey,
              menuProductIdKey: productIdKey,
              cartQuantityKey: productQuantityKey,
              loadOptions: () async {
                return _loadOptionsForItem(
                  cubit: cubit,
                  itemId: itemId,
                  widgetArgs: resolvedWidgetArgs,
                );
              },
              onIncrementSelection: (selectionData) async {
                if (product['HAS_BATCHES'] == true) {
                  Map selectedOptions = {
                    "COMBINATION_ID": selectionData['combinationId'],
                    "SELECTIONS": selectionData['selections'],
                    "VARIANT_PRICE": selectionData['variantPrice'],
                    "ADDONS_TOTAL": selectionData['addonsTotal'],
                    "COMPUTED_PRICE": selectionData['computedPrice'],
                  };
                  Map enrichedProduct = Map.from(product)
                    ..['CUST_ORDER_DETAIL_SELECTED_OPTIONS'] = selectedOptions
                    ..['CUST_ORDER_DETAIL_ITEM_PRICE'] = selectionData['computedPrice'];
                  await cubit.invokeAction(
                    action: {
                      "actionType": "cartAction",
                      "actionName": "showBatchSelection",
                      "product": enrichedProduct,
                    },
                    widgetArgs: resolvedWidgetArgs,
                  );
                } else {
                  await _commitIncrementBatch(
                    cubit: cubit,
                    product: product,
                    productIdKey: productIdKey,
                    productQuantityKey: productQuantityKey,
                    selectionData: selectionData,
                    preFilledCartLineKey: preFilledCartLineKey,
                    widgetArgs: resolvedWidgetArgs,
                  );
                }
              },
              onDecrementLine: (lineKey) async {
                await _decrementLine(
                  cubit: cubit,
                  product: product,
                  cartLineKey: lineKey,
                  widgetArgs: resolvedWidgetArgs,
                );
              },
            ),
          ),
        ];
      },
    );
  }

  Future<Map?> _loadOptionsForItem({
    required MiCubit cubit,
    required dynamic itemId,
    required Map? widgetArgs,
  }) async {
    final rootArgs = widgetArgs ?? {};
    Map optionsCache = Map.from(
      cubit.getData(
            key: "\${root.menuOptions}",
            widgetArgs: rootArgs,
          ) ??
          {},
    );
    Map? optionData = optionsCache[itemId];
    if (optionData != null && optionData.isNotEmpty) {
      return optionData;
    }

    dynamic fetchOptionsAction = cubit.getData(
      key: "\${root.cart.fetchOptions}",
      widgetArgs: rootArgs,
    );
    fetchOptionsAction ??= cubit.getData(
        key: "\${cart.fetchOptions}",
        widgetArgs: {},
      );
    if (fetchOptionsAction == null) return null;

    Map fetchAction = Map.from(fetchOptionsAction as Map);
    Map fetchData = Map.from(fetchAction['data'] ?? {});
    fetchData['ITEM_ID'] = itemId;
    fetchAction['data'] = fetchData;

    Map runtimeData = Map.from(cubit.state.data);
    runtimeData = await cubit.resolveAction(
      action: fetchAction,
      data: runtimeData,
      widgetArgs: rootArgs,
    );
    optionData = getValue(
      key: "\${cart.currentItemOptions}",
      cubit: cubit,
      data: runtimeData,
      widgetArgs: {},
    );
    if (optionData == null) return null;

    optionsCache[itemId] = optionData;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cubit.isClosed) return;
      cubit.updateData(
        key: "\${menuOptions}",
        value: optionsCache,
        widgetArgs: {},
      );
    });
    return optionData;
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
    if (productIdKey == null || productQuantityKey == null) return data;

    if (productKeyMapping != null && productKeyMapping.isNotEmpty) {
      String? mappedIdKey;
      for (final entry in productKeyMapping.entries) {
        if (entry.value == productIdKey) {
          mappedIdKey = '${entry.key}';
          break;
        }
      }
      if (mappedIdKey != null && mappedIdKey.isNotEmpty) {
        productIdKey = mappedIdKey;
      }
    }
    final resolvedProductIdKey = productIdKey;
    final resolvedProductQuantityKey = productQuantityKey;

    dynamic itemId = product[resolvedProductIdKey];
    if (itemId == null) return data;

    cubit.updateData(
      key: "\${cart.currentItemId}",
      value: itemId,
      widgetArgs: {},
    );
    updateValue(
      key: "\${cart.currentItemId}",
      value: itemId,
      data: data,
      widgetArgs: {},
    );

    Map productCartMap =
        getValue(
          key: "\${cart.productCartMap}",
          cubit: cubit,
          data: data,
          widgetArgs: {},
        ) ??
        {};
    List<Map> existingConfigs = CartLineKeyUtil.entriesForItem(
      productCartMap: productCartMap,
      itemId: itemId,
      productIdKey: resolvedProductIdKey,
    );

    if (existingConfigs.isEmpty) {
      await _openOptionsSheet(
        cubit: cubit,
        product: product,
        itemId: itemId,
        productIdKey: resolvedProductIdKey,
        productQuantityKey: resolvedProductQuantityKey,
        widgetArgs: widgetArgs,
      );
      return data;
    }

    WoltModalSheet.show(
      context: cubit.context,
      pageListBuilder: (context) => [
        WoltModalSheetPage(
          hasTopBarLayer: false,
          child: RepeatOrNewSheet(
            itemName: '${product['ITEM_NAME'] ?? 'item'}',
            existingConfigs: existingConfigs,
            onRepeatConfig: (config) {
              Navigator.of(context).pop();
              _openOptionsSheet(
                cubit: cubit,
                product: product,
                itemId: itemId,
                productIdKey: resolvedProductIdKey,
                productQuantityKey: resolvedProductQuantityKey,
                preFilledSelections: _toSelectionMap(
                  config['CUST_ORDER_DETAIL_SELECTED_OPTIONS'],
                ),
                preFilledCartLineKey: CartLineKeyUtil.fromCartEntry(config),
                widgetArgs: widgetArgs,
              );
            },
            onAddNew: () {
              Navigator.of(context).pop();
              _openOptionsSheet(
                cubit: cubit,
                product: product,
                itemId: itemId,
                productIdKey: resolvedProductIdKey,
                productQuantityKey: resolvedProductQuantityKey,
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
