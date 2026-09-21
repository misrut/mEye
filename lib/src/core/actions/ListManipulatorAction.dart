import 'package:flutter/material.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class ListManipulatorAction extends MiAction {
  static const String actionType = 'listManipulator';

  const ListManipulatorAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    List list = List.from(
      getValue(
                key: action['list'],
                data: data,
                widgetArgs: widgetArgs,
                cubit: cubit,
              )
              as List? ??
          [],
    );

    dynamic result = switch (action['method']) {
      'search' => search(list: list, queryTerm: action['queryTerm']),
      'add' => add(
        list: list,
        item: resolve(action['item'], cubit, data, widgetArgs),
      ),
      'remove' => remove(
        list: list,
        item: resolve(action['item'], cubit, data, widgetArgs),
      ),
      'getLastItem' => getLastItem(list: list),
      _ => null,
    };

    if (action['refreshTextFields'] == true) {
      refreshTextFieldsInList(
        list: list,
        result: result,
        listKey: action['list'],
        cubit: cubit,
        widgetArgs: widgetArgs,
      );
    }
    updateValue(
      key: action['resultKey'],
      value: result,
      data: data,
      widgetArgs: widgetArgs,
    );

    return data;
  }

  List search({required List list, required String queryTerm}) {
    return list;
  }

  List add({required List list, required dynamic item}) {
    try {
      if (item is Map) {
        list.add(Map.from(item));
      } else {
        list.add(item);
      }
    } catch (_) {}
    return list;
  }

  List remove({required List list, required dynamic item}) {
    list.remove(item);
    return list;
  }

  void refreshTextFieldsInList({
    required List list,
    required List result,
    required String listKey,
    required MiCubit cubit,
    required Map? widgetArgs,
  }) {
    for (int index = 0; index < list.length; index++) {
      var item = result[index];
      Map newWidgetArgs = DataUtil.updateWidgetArgs({}, [
        listKey,
        '\${[$index]}',
      ]);
      if (item is Map) {
        for (var key in item.keys) {
          if (key is String) {
            String textFieldKey = cubit.getTextFieldKey(
              key: key,
              widgetArgs: newWidgetArgs,
            );
            if (cubit.textFieldControllers.containsKey(textFieldKey)) {
              cubit.textFieldControllers[textFieldKey]?.text = "";
            }
          }
        }
      }
    }
    for (int index = 0; index < result.length; index++) {
      var item = result[index];
      Map newWidgetArgs = DataUtil.updateWidgetArgs({}, [
        listKey,
        '\${[$index]}',
      ]);
      if (item is Map) {
        for (var key in item.keys) {
          if (key is String) {
            String textFieldKey = cubit.getTextFieldKey(
              key: key,
              widgetArgs: newWidgetArgs,
            );
            if (cubit.textFieldControllers.containsKey(textFieldKey)) {
              cubit.textFieldControllers[textFieldKey]?.text = item[key]
                  .toString();
            }
          }
        }
      }
    }
  }

  dynamic getLastItem({required List list}) {
    return list.lastOrNull;
  }

  // dynamic firstWhere({
  //   required List<Map> list,
  //   required List condition,
  // }) {
  //   return list.firstWhere(
  //     (element) => ,
  //     orElse: () => {},
  //   );
  // }
}
