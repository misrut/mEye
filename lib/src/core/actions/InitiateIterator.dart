import 'dart:async';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class InitiateIterator extends MiAction {
  static const String actionType = 'initiateIterator';

  const InitiateIterator();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    dynamic list = resolve(action['list'], cubit, data, widgetArgs);
    String? listId = action['listId'];

    if (listId == null || listId.isEmpty) {
      print("listId is required for initiateIterator.");
    }
    if (list == null || (list is! List && list is! String)) {
      print("list must be a valid List or a key referencing a list in data.");
    }
    if (list is String) {
      list = data[list] ?? [];
      print("list is: " + list);
    }

    if (list is! List || list.isEmpty) {
      throw Exception("The resolved list is empty or invalid.");
    }

    // Store the list in the data map
    data[listId] = list;

    // Optionally, initialize currentItemKey to null
    String currentItemKey = action['currentItemKey'] ?? 'currentItem';
    data[currentItemKey] = null;

    print(list);
    print(listId);
    print(currentItemKey);
    return data;
  }
}
