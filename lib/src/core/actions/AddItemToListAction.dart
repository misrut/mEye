import 'dart:async';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class AddToListAction extends MiAction {
  static const String actionType = 'addToListAction';

  const AddToListAction();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Get the listKey and item from the action
    String listKey = action['listKey'] ?? 'list';
    Map item = action['item'] ?? {};
    print(listKey);
    print(item);

    // Get the existing list from data or initialize a new list
    List currentList = data[listKey] ?? [];

    // Add the new item to the list
    currentList.add(item);

    // Update the list in the data
    updateValue(
      key: listKey,
      value: currentList,
      data: data,
      widgetArgs: widgetArgs,
    );

    return data;
  }
}
