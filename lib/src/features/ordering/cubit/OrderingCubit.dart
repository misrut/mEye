import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class OrderingCubit<T extends MiState> extends MiCubit<T> {
  OrderingCubit({required super.context, T? initialState})
      : super(initialState ?? (MiState.init() as T));

  @override
  void init() async {
    emit(state.copyWith(
        pageState: PageState.loading, data: Map.from(state.pageArgs)) as T);
    await resolveAction(action: 'init', data: state.data, widgetArgs: null);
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
    String itemId = DataUtil.extractKey(
        key: getDataFromCubitConfig(key: "\${pageItemsId}", widgetArgs: null));
    // if (items.isNotEmpty) {
    //   if (!items.first.containsKey(itemId)) {
    //     if ((items.first['ITEMS'] is List) &&
    //         (items.first['ITEMS'] as List).isNotEmpty &&
    //         (items.first['ITEMS'] as List).first is Map &&
    //         (items.first['ITEMS'] as List).first[itemId] != null) {
    //       List<Map> updatedItems = [];
    //       for (var item in items) {
    //         for (var subItem in item['ITEMS']) {
    //           updatedItems.add(subItem);
    //         }
    //       }
    //       items = updatedItems;
    //     }
    //   }
    // }
    String? qtyKey =
        getDataFromCubitConfig(key: "\${pageItemsQuantity}", widgetArgs: null);
    if (qtyKey != null) {
      qtyKey = DataUtil.extractKey(key: qtyKey);
    }
    List<Map> selectedItems =
        (getData(key: "\${selectedItems}", widgetArgs: null) as List? ?? [])
            .cast<Map>();
    if (selectedItems.isNotEmpty) {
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
      data = await resolveAction(
        action: {
          "actionType": "updateData",
          "key": "\${cartBaseData.ITEMS}",
          "value": "\${SELECTED_ITEMS}"
        },
        data: data,
        widgetArgs: null,
      );
      resolveAction(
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
    List<Map> items =
        ((getData(key: "\${menu}", widgetArgs: null) as List?) ?? [])
            .cast<Map>()
            .toList();
    // List list = items.where((element) => element['selected'] == true).toList();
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
  }

  // Future<List<Map>> save() async {
  //   List<Map> items =
  //       ((getData(key: "\${itemResponse.ITEMS}", widgetArgs: null) as List?) ??
  //               [])
  //           .cast<Map>()
  //           .toList();
  //   return items.where((element) => element['selected'] == true).toList();
  // }
}
