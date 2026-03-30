import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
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
      if (kDebugMode) {
        debugPrint('InitiateIterator: listId is required.');
      }
    }
    if (list == null || (list is! List && list is! String)) {
      if (kDebugMode) {
        debugPrint(
            'InitiateIterator: list must be a List or a key referencing a list in data.');
      }
    }
    if (list is String) {
      list = data[list] ?? [];
      if (kDebugMode) {
        debugPrint('InitiateIterator: resolved list from key (length=${(list as List).length}).');
      }
    }

    if (list is! List || list.isEmpty) {
      throw Exception("The resolved list is empty or invalid.");
    }

    data[listId] = list;

    String currentItemKey = action['currentItemKey'] ?? 'currentItem';
    data[currentItemKey] = null;
    return data;
  }
}
