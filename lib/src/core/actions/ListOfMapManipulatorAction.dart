import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ListOfMapManipulatorAction extends MiAction {
  static const String actionType = 'manipulateListOfMap';

  const ListOfMapManipulatorAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    List<Map>? list = (getValue(
      key: action['list'],
      data: data,
      widgetArgs: widgetArgs,
      cubit: cubit,
    ) as List?)
        ?.cast<Map>();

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

  List<Map> search({
    required List<Map> list,
    required String queryTerm,
  }) {
    return list;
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
