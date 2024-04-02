import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ListOfMapManipulatorAction extends MiAction {
  static const String actionType = 'manipulateListOfMap';

  const ListOfMapManipulatorAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    List<Map<String, dynamic>>? list = (getValue(
      key: action['list'],
      data: data,
      widgetArgs: widgetArgs,
      cubit: cubit,
    ) as List?)
        ?.cast<Map<String, dynamic>>();

    if (list != null && list.isNotEmpty) {
      var result = switch (action['method']) {
        'search' => search(
            list: list,
            queryTerm: action['queryTerm'],
          ),
        _ => null
      };
      updateValue(
        key: action['resultKey'],
        value: result,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return data;
  }

  List<Map<String, dynamic>> search({
    required List<Map<String, dynamic>> list,
    required String queryTerm,
  }) {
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
