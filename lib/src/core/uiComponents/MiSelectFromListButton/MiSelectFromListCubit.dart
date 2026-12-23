import 'package:go_router/go_router.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class MiSelectFromListCubit extends MiCubit<MiState> {
  MiSelectFromListCubit({required super.context}) : super(MiState.init());

  @override
  void init() async {
    emit(state.copyWith(
        pageState: PageState.loading, data: Map.from(state.pageArgs)));
    List<Map> items = [];
    List<Map>? itemList =
        (getData(key: "\${itemList}", widgetArgs: null) as List?)?.cast<Map>();
    if (itemList == null) {
      Map apiCall = getData(key: "\${pageItemsApi}", widgetArgs: null);
      apiCall['stateKey'] = '\${itemResponse}';
      await invokeAction(action: apiCall, widgetArgs: null);
      items = ((getData(key: "\${itemResponse.DATA.ITEMS}", widgetArgs: null)
                  as List?) ??
              [])
          .cast<Map>()
          .toList();
    } else {
      items = itemList;
      updateData(key: "\${itemResponse}", value: {}, widgetArgs: null);
    }
    String itemId = getData(key: "\${pageItemsId}", widgetArgs: null);
    if (items.isNotEmpty) {
      if (!items.first.containsKey(itemId)) {
        // Grouped response (categories with a nested ITEMS list): flatten it. Check every
        // group, not just the first, because an empty category comes back as one placeholder
        // row whose id is null and must not decide the shape or become a selectable item.
        final bool isGrouped = items.any((item) =>
            item['ITEMS'] is List &&
            (item['ITEMS'] as List)
                .any((subItem) => subItem is Map && subItem.containsKey(itemId)));
        if (isGrouped) {
          List<Map> updatedItems = [];
          for (var item in items) {
            for (var subItem in (item['ITEMS'] as List? ?? [])) {
              if (subItem is Map && subItem[itemId] != null) {
                updatedItems.add(subItem);
              }
            }
          }
          items = updatedItems;
        }
      }
    }
    String? qtyKey = getData(key: "\${pageItemsQuantity}", widgetArgs: null);
    if (qtyKey != null) {
      qtyKey = DataUtil.extractKey(key: qtyKey);
    }
    List<Map> selectedItems =
        (getData(key: "\${selectedItems}", widgetArgs: null) as List? ?? [])
            .cast<Map>();
    if (selectedItems.isNotEmpty) {
      for (int i = 0; i < items.length; i++) {
        for (int j = 0; j < selectedItems.length; j++) {
          if (items[i][itemId].toString() ==
              selectedItems[j][itemId].toString()) {
            if (qtyKey != null) {
              items[i][qtyKey] = selectedItems[j][qtyKey] ?? 1;
            }
            items[i]['selected'] = true;
            break;
          }
        }
      }
    }
    updateData(
        key: "\${selectedItemsLength}",
        value: selectedItems.length,
        widgetArgs: null);

    updateData(key: "\${itemResponse.ITEMS}", value: items, widgetArgs: null);
    emit(state.copyWith(pageState: PageState.success));
  }

  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (action['actionType'] == 'save') {
      await save();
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
    }
    return data;
  }

  Future<void> save() async {
    List<Map> items =
        ((getData(key: "\${itemResponse.ITEMS}", widgetArgs: null) as List?) ??
                [])
            .cast<Map>()
            .toList();
    List list = items.where((element) => element['selected'] == true).toList();
    Map? saveApiCall = getData(key: "\${pageSaveApi}", widgetArgs: null);
    if (saveApiCall != null) {
      saveApiCall['data']['ITEMS'] = list;
      await invokeAction(action: saveApiCall, widgetArgs: null);
    }
    if (context.mounted) {
      GoRouter.of(context).pop(list);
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
