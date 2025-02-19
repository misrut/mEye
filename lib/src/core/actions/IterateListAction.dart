import 'dart:async';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class IterateListAction extends MiAction {
  static const String actionType = 'iterateList';

  const IterateListAction();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? listId = action['listId'];
    String currentItemKey =
        DataUtil.extractKey(key: action['currentItemKey']) ?? 'currentItem';

    if (listId == null) {
      throw ArgumentError('listId is required for iterateListAction');
    }

    List<dynamic>? list = data[listId] as List<dynamic>?;
    if (list == null || list.isEmpty) {
      throw StateError('List with id $listId is not initialized or empty.');
    }

    dynamic currentItem = data[currentItemKey];

    int nextIndex = 0;
    if (currentItem != null) {
      int currentIndex = list.indexOf(currentItem);
      if (currentIndex >= 0 && currentIndex < list.length - 1) {
        nextIndex = currentIndex + 1;
      } else {
        data[currentItemKey] = "LIST_FINISHED";
      }
    }

    if (data[currentItemKey] != "LIST_FINISHED") {
      data[currentItemKey] = list[nextIndex];
    }

    dynamic curItem = data[currentItemKey];

    updateValue(
      key: currentItemKey,
      value: curItem,
      data: data,
      widgetArgs: widgetArgs,
    );

    return data;
  }
}
