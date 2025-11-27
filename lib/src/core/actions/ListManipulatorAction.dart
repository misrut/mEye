import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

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
    List list = List.from(getValue(
          key: action['list'],
          data: data,
          widgetArgs: widgetArgs,
          cubit: cubit,
        ) as List? ??
        []);

    dynamic result = switch (action['method']) {
      'search' => search(
          list: list,
          queryTerm: action['queryTerm'],
        ),
      'add' => add(
          list: list,
          item: action['item'],
        ),
      'remove' => remove(
          list: list,
          item: action['item'],
        ),
      'getLastItem' => getLastItem(
          list: list,
        ),
      _ => null
    };
    updateValue(
      key: action['resultKey'],
      value: result,
      data: data,
      widgetArgs: widgetArgs,
    );

    return data;
  }

  List search({
    required List list,
    required String queryTerm,
  }) {
    return list;
  }

  List add({
    required List list,
    required dynamic item,
  }) {
    try {
      if (item is Map) {
        list.add(Map.from(item));
      } else {
        list.add(item);
      }
    } catch (_) {}
    return list;
  }

  List remove({
    required List list,
    required dynamic item,
  }) {
    list.remove(item);
    return list;
  }

  dynamic getLastItem({
    required List list,
  }) {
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
