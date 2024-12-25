import 'dart:async';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class IterateListAction extends MiAction {
  static const String actionType = 'iterateListAction';

  const IterateListAction();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? listId = action['listId'];
    String currentItemKey = action['currentItemKey'] ?? 'currentItem';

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
        print(currentIndex);
        nextIndex = currentIndex + 1;
      } else {
        data[currentItemKey] = "LIST_FINISHED";
        print("fini");
        print(data[currentItemKey]);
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

    print('currentItem: $currentItem');
    print('nextIndex: $nextIndex');

    return data;
  }
}
