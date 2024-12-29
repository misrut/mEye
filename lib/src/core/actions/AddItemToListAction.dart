import 'dart:async';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class AddItemToListAction extends MiAction {
  static const String actionType = 'addItemToListAction';

  const AddItemToListAction();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String listKey = action['listKey'] ?? 'list';
    String currentListKey = action['currentListKey'] ?? 'currentList';
    Map item = Map<String, dynamic>.from(
        resolve(action['item'] ?? {}, cubit, data, widgetArgs, deep: true));
    String currentIndexKey = '${listKey}_currentIndex';

    if (data[listKey] == null) {
      updateValue(
        key: listKey,
        value: [],
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    int currentIndex = data[currentIndexKey] ?? 0;

    List currentList = List<Map<String, dynamic>>.from(data[listKey] ?? []);

    if (currentIndex < currentList.length) {
      currentList[currentIndex] = item;
    } else {
      currentList.add(item);
      data[listKey] = currentList;
    }

    currentIndex = currentIndex + 1;
    data[currentIndexKey] = currentIndex;

    updateValue(
      key: listKey,
      value: currentList,
      data: data,
      widgetArgs: widgetArgs,
    );

    updateValue(
      key: currentListKey,
      value: currentList,
      data: data,
      widgetArgs: widgetArgs,
    );

    updateValue(
      key: currentIndexKey,
      value: currentIndex,
      data: data,
      widgetArgs: widgetArgs,
    );

    print("Updated currentList value after adding item:");
    print(currentList);
    print("Updated Current Index after adding item: $currentIndex");
    print("data[currentIndexKey]: ${data[currentIndexKey]}");
    print("data[listKey]: ${data[listKey]}");

    return data;
  }
}
