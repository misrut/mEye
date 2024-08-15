import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ListManipulatorAction extends MiAction {
  static const String actionType = 'listManipulator';

  const ListManipulatorAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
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
      list.add(item);
    } catch (_) {}
    return list;
  }

  // dynamic firstWhere({
  //   required List<Map<String, dynamic>> list,
  //   required List condition,
  // }) {
  //   return list.firstWhere(
  //     (element) => ,
  //     orElse: () => {},
  //   );
  // }
}
