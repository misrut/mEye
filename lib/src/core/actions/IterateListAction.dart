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
    dynamic listSource = action['list'];
    List<dynamic> list;
    print(listSource);
    print(data);
    print(data[listSource]);
    if (listSource is String) {
      list = data[listSource] ?? [];
    } else if (listSource is List) {
      list = listSource;
    } else {
      throw Exception(
          "Invalid list source. Must be a key in data or a direct list.");
    }

    dynamic currentItem = data['currentItem'];

    if (list.isEmpty) {
      throw Exception("List is empty. Provide a valid list.");
    }

    if (currentItem == null) {
      currentItem = list[0];
    } else {
      int currentIndex = list.indexOf(currentItem);

      if (currentIndex == -1 || currentIndex + 1 >= list.length) {
        currentItem = "LIST_FINISHED";
      } else {
        currentItem = list[currentIndex + 1];
      }
    }

    String currentItemKey = action['currentItemKey'] ?? 'currentItem';
    updateValue(
      key: currentItemKey,
      value: currentItem,
      data: data,
      widgetArgs: widgetArgs,
    );

    // Return updated data
    return data;
  }
}
