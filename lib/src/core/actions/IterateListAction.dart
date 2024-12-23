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
    // Fetch listId and currentItemKey from the action
    String? listId = action['listId'];
    String currentItemKey = action['currentItemKey'] ?? 'currentItem';

    if (listId == null) {
      throw ArgumentError('listId is required for iterateListAction');
    }

    // Retrieve the list and currentItem from data
    List<dynamic>? list = data[listId] as List<dynamic>?;
    if (list == null || list.isEmpty) {
      throw StateError('List with id $listId is not initialized or empty.');
    }

    dynamic currentItem = data[currentItemKey];
     updateValue(
        key: currentItemKey,
        value: currentItem,
        data: data,
        widgetArgs: widgetArgs,
      );
    // Determine the next item to iterate
    int nextIndex = 0; // Default to the first item
    if (currentItem != null) {
      int currentIndex = list.indexOf(currentItem);
      if (currentIndex >= 0 && currentIndex < list.length - 1) {
        nextIndex = currentIndex + 1;
      } else {
        // End of list, set to LIST_FINISHED
        data[currentItemKey] = "LIST_FINISHED";
        return data;
      }
    }

    // Update the currentItem
    data[currentItemKey] = list[nextIndex];
    print('currentItem: ${data[currentItemKey]}');
    print('nextIndex: $nextIndex');

    // Return the updated data
    return data;
  }
}
