import 'dart:convert';

import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/cart/actions/CartAction.dart';
import 'package:meye/src/features/cart/actions/CreateCartAction.dart';
import 'package:meye/src/features/cart/actions/DecrementCartAction.dart';
import 'package:meye/src/features/cart/actions/EditCartAction.dart';
import 'package:meye/src/features/cart/actions/IncrementCartAction.dart';
import 'package:meye/src/features/cart/actions/ReviewCartAction.dart';
import 'package:meye/src/features/cart/actions/SaveCartAction.dart';
import 'package:meye/src/features/cart/actions/SetCartItemsAction.dart';
import 'package:meye/src/features/cart/actions/SetProductCartMapAction.dart';
import 'package:meye/src/features/cart/actions/ShowBatchSelectionSheetAction.dart';
import 'package:meye/src/features/cart/actions/ShowOptionsSheetAction.dart';
import 'package:meye/src/features/cart/actions/UpdateCartAction.dart';
import 'package:meye/src/features/cart/ui/CartAddButton/CartAddButtonBuilder.dart';
import 'package:meye/src/features/cart/utils/CartUtil.dart';

class OrderingCubit<T extends MiState> extends MiCubit<T> {
  OrderingCubit({required super.context, T? initialState})
      : super(initialState ?? (MiState.init() as T));

  @override
  Map<String, MiAction>? getAdditionalActionProcessors() {
    return {
      CartAction.actionType: const CartAction(),
      CreateCartAction.actionType: const CreateCartAction(),
      UpdateCartAction.actionType: const UpdateCartAction(),
      SetCartItemsAction.actionType: const SetCartItemsAction(),
      SetProductCartMapAction.actionType: const SetProductCartMapAction(),
      ShowOptionsSheetAction.actionType: const ShowOptionsSheetAction(),
      ShowBatchSelectionSheetAction.actionType: const ShowBatchSelectionSheetAction(),
      IncrementCartAction.actionType: const IncrementCartAction(),
      DecrementCartAction.actionType: const DecrementCartAction(),
      ReviewCartAction.actionType: const ReviewCartAction(),
      EditCartAction.actionType: const EditCartAction(),
      SaveCartAction.actionType: const SaveCartAction(),
    };
  }

  @override
  Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
    return {CartAddButtonBuilder.componentName: const CartAddButtonBuilder()};
  }

  void _initCartConfig() {
    Map? cartConfig = json.decode(json.encode((state.uiConfig['cart'])));
    if (cartConfig != null) {
      updateData(key: "\${cart}", value: cartConfig, widgetArgs: {});
      if (cartConfig['enabled'] == null) {
        updateData(key: "\${cart.enabled}", value: true, widgetArgs: {});
      }
    }
  }

  @override
  void init() async {
    emit(state.copyWith(
        pageState: PageState.loading, data: Map.from(state.pageArgs)) as T);
    _initCartConfig();
    await resolveAction(action: 'init', data: state.data, widgetArgs: null);
    CartUtil.syncOrderBaseData(this);
    List<Map> items = [];
    List<Map>? itemList =
        (getData(key: "\${itemList}", widgetArgs: null) as List?)?.cast<Map>();
    if (itemList == null) {
      Map apiCall =
          getDataFromCubitConfig(key: "\${pageItemsApi}", widgetArgs: null);
      apiCall['stateKey'] = '\${menu}';
      apiCall['innerKey'] = '\${DATA.ITEMS}';
      await resolveAction(action: apiCall, data: state.data, widgetArgs: null);
      items = ((getData(key: "\${menu}", widgetArgs: null) as List?) ?? [])
          .cast<Map>()
          .toList();
    } else {
      items = itemList;
      updateData(key: "\${menu}", value: [], widgetArgs: null);
    }
    if (CartUtil.isCartEnabled(this)) {
      await resolveAction(
        action: {"actionType": SetProductCartMapAction.actionType},
        data: state.data,
        widgetArgs: null,
      );
      CartUtil.mirrorCartBaseData(this);
    }
    String itemId = DataUtil.extractKey(
        key: getDataFromCubitConfig(key: "\${pageItemsId}", widgetArgs: null));
    String? qtyKey =
        getDataFromCubitConfig(key: "\${pageItemsQuantity}", widgetArgs: null);
    if (qtyKey != null) {
      qtyKey = DataUtil.extractKey(key: qtyKey);
    }
    List<Map> selectedItems =
        (getData(key: "\${selectedItems}", widgetArgs: null) as List? ?? [])
            .cast<Map>();
    if (selectedItems.isNotEmpty && !CartUtil.isCartEnabled(this)) {
      for (int i = 0; i < items.length; i++) {
        List<Map> innerItems = (items[i]['ITEMS'] as List?)?.cast<Map>() ?? [];
        for (int j = 0; j < innerItems.length; j++) {
          for (int k = 0; k < selectedItems.length; k++) {
            if (items[i]['ITEMS'][j][itemId].toString() ==
                selectedItems[k][itemId].toString()) {
              if (qtyKey != null) {
                items[i]['ITEMS'][j][qtyKey] = selectedItems[k][qtyKey] ?? 1;
              }
              items[i]['ITEMS'][j]['selected'] = true;
              break;
            }
          }
        }
      }
    }
    updateData(
        key: "\${selectedItemsLength}",
        value: selectedItems.length,
        widgetArgs: null);

    updateData(key: "\${menu}", value: items, widgetArgs: null);
    emit(state.copyWith(pageState: PageState.success) as T);
  }

  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (action['actionType'] == 'save') {
      await save(data: data, widgetArgs: widgetArgs);
    } else if (action['actionType'] == 'syncCartToOrderBaseData') {
      return CartUtil.flushCartToOrderBase(this, data, widgetArgs: widgetArgs);
    } else if (action['actionType'] == 'selectItem') {
      DataUtil.updateValue(
        key: "\${selected}",
        value:
            !(getData(key: '\${selected}', widgetArgs: widgetArgs) as bool? ??
                false),
        data: data,
        extraArgs: widgetArgs,
      );
      return resolveAction(
        action: "updateLength",
        data: data,
        widgetArgs: widgetArgs,
      );
    } else if (action['actionType'] == 'updateLength') {
      int selectedItemsLength = getData(
        key: "\${selectedItemsLength}",
        widgetArgs: null,
      );
      if ((getData(key: '\${selected}', widgetArgs: widgetArgs) as bool? ??
          false)) {
        selectedItemsLength += 1;
      } else {
        selectedItemsLength -= 1;
      }
      DataUtil.updateValue(
        key: "\${selectedItemsLength}",
        value: selectedItemsLength,
        data: data,
        extraArgs: null,
      );
    } else if (action['actionType'] == 'updateOrderMerchant') {
      if (CartUtil.isCartEnabled(this)) {
        data = await CartUtil.flushCartToOrderBase(
          this,
          data,
          widgetArgs: widgetArgs,
        );
      } else {
        data = await resolveAction(
          action: {
            "actionType": "updateData",
            "key": "\${cartBaseData.ITEMS}",
            "value": "\${SELECTED_ITEMS}"
          },
          data: data,
          widgetArgs: null,
        );
      }
      await resolveAction(
        action: [
          {
            "actionType": "apiCall",
            "path": "/gl",
            "apiWorkflow": "order",
            "apiAction": "updateMerchantNew",
            "data": "\${cartBaseData}"
          }
        ],
        data: data,
        widgetArgs: null,
      );
      return data;
    }

    return data;
  }

  Future<void> save({required Map data, required Map? widgetArgs}) async {
    if (CartUtil.isCartEnabled(this)) {
      await CartUtil.flushCartToOrderBase(this, data, widgetArgs: widgetArgs);
      String? selectedItemsKey =
          getDataFromCubitConfig(key: "\${selectedItems}", widgetArgs: null);
      if (selectedItemsKey != null) {
        final items = getData(key: "\${cart.baseData.ITEMS}", widgetArgs: null);
        DataUtil.updateValue(
          key: selectedItemsKey,
          value: items ?? [],
          data: data,
          extraArgs: null,
        );
      }
    } else {
      List<Map> items =
          ((getData(key: "\${menu}", widgetArgs: null) as List?) ?? [])
              .cast<Map>()
              .toList();
      List selectedItems = [];
      for (var item in items) {
        for (var subItem in item['ITEMS']) {
          if (subItem['selected'] == true) {
            selectedItems.add(subItem);
          }
        }
      }
      String? selectedItemsKey =
          getDataFromCubitConfig(key: "\${selectedItems}", widgetArgs: null);
      if (selectedItemsKey != null) {
        DataUtil.updateValue(
            key: selectedItemsKey,
            value: selectedItems,
            data: data,
            extraArgs: null);
      }
      Map? saveApiCall =
          getDataFromCubitConfig(key: "\${pageSaveApi}", widgetArgs: null);
      if (saveApiCall != null) {
        saveApiCall['data']['ITEMS'] = selectedItems;
        await invokeAction(action: saveApiCall, widgetArgs: null);
      }
      return;
    }
    Map? saveApiCall =
        getDataFromCubitConfig(key: "\${pageSaveApi}", widgetArgs: null);
    if (saveApiCall != null) {
      final items = getData(key: "\${cart.baseData.ITEMS}", widgetArgs: null);
      saveApiCall['data']['ITEMS'] = items ?? [];
      await invokeAction(action: saveApiCall, widgetArgs: null);
    }
  }
}
