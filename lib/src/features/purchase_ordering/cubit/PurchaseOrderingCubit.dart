import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/features/cart/ui/CartAddButton/CartAddButtonBuilder.dart';
import 'package:meye/src/features/purchase_ordering/actions/ShowBatchEntrySheetAction.dart';
import 'package:meye/src/features/purchase_ordering/ui/PurchaseCartAddButton.dart';

class PurchaseOrderingCubit<T extends MiState> extends MiCubit<T> {
  PurchaseOrderingCubit({required super.context, T? initialState})
      : super(initialState ?? (MiState.init() as T));

  @override
  Map<String, MiAction>? getAdditionalActionProcessors() {
    return {
      ShowBatchEntrySheetAction.actionType: const ShowBatchEntrySheetAction(),
    };
  }

  @override
  Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
    return {
      PurchaseCartAddButtonBuilder.componentName:
          const PurchaseCartAddButtonBuilder(),
      CartAddButtonBuilder.componentName: const CartAddButtonBuilder(),
    };
  }

  void _initCartConfig() {
    Map? cartConfig = json.decode(json.encode((state.uiConfig['cart'] ?? {})));
    updateData(key: "\${cart}", value: cartConfig, widgetArgs: {});
    updateData(key: "\${cart.enabled}", value: true, widgetArgs: {});
    updateData(key: "\${cart.productCartMap}", value: {}, widgetArgs: {});
    updateData(key: "\${cartBaseData.ITEMS}", value: [], widgetArgs: {});
  }

  @override
  void init() async {
    emit(state.copyWith(
        pageState: PageState.loading, data: Map.from(state.pageArgs)) as T);
    _initCartConfig();

    await resolveAction(action: 'init', data: state.data, widgetArgs: null);

    List<Map> items = [];
    List<Map>? itemList =
        (getData(key: "\${itemList}", widgetArgs: null) as List?)?.cast<Map>();

    if (itemList == null) {
      Map? apiCall =
          getDataFromCubitConfig(key: "\${pageItemsApi}", widgetArgs: null);
      if (apiCall != null) {
        apiCall = Map.from(apiCall);
        apiCall['stateKey'] = '\${menu}';
        apiCall['innerKey'] = '\${DATA.ITEMS}';
        await resolveAction(action: apiCall, data: state.data, widgetArgs: null);
        items = ((getData(key: "\${menu}", widgetArgs: null) as List?) ?? [])
            .cast<Map>()
            .toList();
      }
    } else {
      items = itemList;
      updateData(key: "\${menu}", value: [], widgetArgs: null);
    }

    updateData(key: "\${menu}", value: items, widgetArgs: null);
    updateData(key: "\${cartBaseData.ITEMS}", value: [], widgetArgs: null);
    updateData(key: "\${selectedItemsLength}", value: 0, widgetArgs: null);

    emit(state.copyWith(pageState: PageState.success) as T);
  }

  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    final actionType = action['actionType'];

    if (actionType == 'purchaseCartAction_addBatchEntry') {
      return _addBatchEntry(action, data, widgetArgs);
    } else if (actionType == 'purchaseCartAction_removeBatchEntry') {
      return _removeBatchEntry(action, data, widgetArgs);
    } else if (actionType == 'proceedToConfirmOrder' || actionType == 'savePurchaseOrderBill') {
      return _proceedToConfirmOrder(action, data, widgetArgs);
    }

    return data;
  }

  void _recalculateCartTotals(List<Map> itemsList) {
    double subtotal = 0.0;
    for (var itm in itemsList) {
      double q = double.tryParse('${itm['QTY'] ?? itm['CUST_ORDER_DETAIL_QTY'] ?? 0}') ?? 0.0;
      double p = double.tryParse('${itm['ITEM_PRICE'] ?? itm['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? 0}') ?? 0.0;
      subtotal += (q * p);
    }
    updateData(key: "\${cartBaseData.SUBTOTAL}", value: subtotal, widgetArgs: null);
    updateData(key: "\${cartBaseData.TOTAL_VALUE}", value: subtotal, widgetArgs: null);
  }

  Future<Map> _addBatchEntry(Map action, Map data, Map? widgetArgs) async {
    Map product = Map.from(action['product'] ?? {});
    String? cartLineKey = action['cartLineKey'];
    String? oldCartLineKey = action['oldCartLineKey'];
    if (product.isEmpty || cartLineKey == null) return data;

    Map productCartMap = Map.from(
      getData(key: "\${cart.productCartMap}", widgetArgs: null) ?? {},
    );

    if (oldCartLineKey != null && oldCartLineKey != cartLineKey) {
      productCartMap.remove(oldCartLineKey);
    }

    productCartMap[cartLineKey] = product;
    updateData(key: "\${cart.productCartMap}", value: productCartMap, widgetArgs: null);

    List<Map> itemsList = productCartMap.values.cast<Map>().toList();
    updateData(key: "\${cartBaseData.ITEMS}", value: itemsList, widgetArgs: null);
    updateData(key: "\${selectedItemsLength}", value: itemsList.length, widgetArgs: null);
    _recalculateCartTotals(itemsList);

    emit(state.copyWith(data: Map.from(state.data)) as T);
    return state.data;
  }

  Future<Map> _removeBatchEntry(Map action, Map data, Map? widgetArgs) async {
    String? cartLineKey = action['cartLineKey'];
    if (cartLineKey == null) return data;

    Map productCartMap = Map.from(
      getData(key: "\${cart.productCartMap}", widgetArgs: null) ?? {},
    );

    productCartMap.remove(cartLineKey);
    updateData(key: "\${cart.productCartMap}", value: productCartMap, widgetArgs: null);

    List<Map> itemsList = productCartMap.values.cast<Map>().toList();
    updateData(key: "\${cartBaseData.ITEMS}", value: itemsList, widgetArgs: null);
    updateData(key: "\${selectedItemsLength}", value: itemsList.length, widgetArgs: null);
    _recalculateCartTotals(itemsList);

    emit(state.copyWith(data: Map.from(state.data)) as T);
    return state.data;
  }

  Future<Map> _proceedToConfirmOrder(Map action, Map data, Map? widgetArgs) async {
    List items = getData(key: "\${cartBaseData.ITEMS}", widgetArgs: null) ?? [];
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one batch to the bill.')),
      );
      return data;
    }

    final dynamic orgId = getData(key: "\${global.user.ORGANIZATION_ID}", widgetArgs: null) ??
        getData(key: "\${organization_id}", widgetArgs: null);
    final dynamic merchId = getData(key: "\${global.user.MERCH_ID}", widgetArgs: null) ??
        getData(key: "\${app_merchant_id}", widgetArgs: null);

    List<Map<String, dynamic>> formattedItems = items.map((item) {
      final itm = Map.from(item);
      return {
        "ITEM_ID": itm['ITEM_ID'] ?? itm['CUST_ORDER_DETAIL_ITEM_ID'],
        "ITEM_NAME": itm['ITEM_NAME'] ?? itm['CUST_ORDER_DETAIL_ITEM_NAME'],
        "ITEM_CODE": itm['ITEM_CODE'] ?? itm['CUST_ORDER_DETAIL_ITEM_CODE'] ?? '',
        "ITEM_PRICE": itm['ITEM_PRICE'] ?? itm['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? 0,
        "QTY": itm['QTY'] ?? itm['CUST_ORDER_DETAIL_QTY'] ?? 1,
        "BATCH_CODE": itm['BATCH_CODE'] ?? itm['CUST_ORDER_DETAIL_BATCH_CODE'] ?? '',
        "EXPIRY_DATE": itm['EXPIRY_DATE'] ?? itm['CUST_ORDER_DETAIL_EXPIRY_DATE'],
      };
    }).toList();

    double subtotal = 0.0;
    for (var itm in formattedItems) {
      double q = double.tryParse('${itm['QTY'] ?? 0}') ?? 0.0;
      double p = double.tryParse('${itm['ITEM_PRICE'] ?? 0}') ?? 0.0;
      subtotal += (q * p);
    }

    final String poNumber = getData(key: "\${cartBaseData.PO_NUMBER}", widgetArgs: null) ??
        'PO-${DateTime.now().millisecondsSinceEpoch}';
    final String billDate = getData(key: "\${cartBaseData.BILL_DATE}", widgetArgs: null) ??
        DateTime.now().toIso8601String().substring(0, 10);

    final orderBaseData = {
      "ORGANIZATION_ID": orgId,
      "APP_MERCHANT_ID": merchId,
      "PO_NUMBER": poNumber,
      "BILL_DATE": billDate,
      "STATUS": "Received",
      "SUPPLIER_ID": getData(key: "\${cartBaseData.SUPPLIER_ID}", widgetArgs: null),
      "SUPPLIER_NAME": getData(key: "\${cartBaseData.SUPPLIER_NAME}", widgetArgs: null) ?? '',
      "SUPPLIER_PHONE": getData(key: "\${cartBaseData.SUPPLIER_PHONE}", widgetArgs: null) ?? '',
      "SUPPLIER_EMAIL": getData(key: "\${cartBaseData.SUPPLIER_EMAIL}", widgetArgs: null) ?? '',
      "SUPPLIER_ADDRESS": getData(key: "\${cartBaseData.SUPPLIER_ADDRESS}", widgetArgs: null) ?? '',
      "SUPPLIER_GSTIN": getData(key: "\${cartBaseData.SUPPLIER_GSTIN}", widgetArgs: null) ?? '',
      "SUPPLIER_DL_NO": getData(key: "\${cartBaseData.SUPPLIER_DL_NO}", widgetArgs: null) ?? '',
      "ADDITIONAL_CHARGES": 0.0,
      "ADDITIONAL_CHARGES_NAME": '',
      "ADDITIONAL_DISCOUNT": 0.0,
      "IS_IGST": false,
      "NOTES": '',
      "INVOICE_IMAGE": [],
      "SUBTOTAL": subtotal,
      "TOTAL_VALUE": subtotal,
      "ITEMS": formattedItems,
      "org_role": getData(key: "\${INVENTORY_ACCESS.org_role}", widgetArgs: null),
      "merchant_inventory_role": getData(key: "\${INVENTORY_ACCESS.merchant_inventory_role}", widgetArgs: null),
      "merchant_inventory_enabled": getData(key: "\${INVENTORY_ACCESS.merchant_inventory_enabled}", widgetArgs: null),
    };

    updateData(key: "\${ORDER_BASE_DATA}", value: orderBaseData, widgetArgs: null);

    final dynamic inventoryAccess = getData(key: "\${INVENTORY_ACCESS}", widgetArgs: null);

    await resolveAction(
      action: {
        "actionType": "navigate",
        "navigationType": "push",
        "pageUrl": "/purchase-ordering-confirm-order",
        "pageArgs": {
          "ORDER_BASE_DATA": orderBaseData,
          "INVENTORY_ACCESS": inventoryAccess,
        },
      },
      data: state.data,
      widgetArgs: null,
    );

    return state.data;
  }
}
