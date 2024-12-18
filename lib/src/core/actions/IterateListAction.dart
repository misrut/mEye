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
    List<dynamic> list = action['list'] ?? [];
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

    // Update the data map using updateValue method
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
