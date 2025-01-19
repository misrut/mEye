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
    List<Map>? list = List.from((getValue(
          key: action['listKey'],
          data: data,
          widgetArgs: widgetArgs,
          cubit: cubit,
        ) as List?)
            ?.cast<Map>() ??
        []);

    if (list != null && list.isNotEmpty) {
      var result = switch (action['method']) {
        'search' => search(
            list: list,
            queryTerm: action['queryTerm'],
          ),
        'filter' => filter(
            list: list,
            filterCondition: action['filterCondition'],
            cubit: cubit,
            widgetArgs: widgetArgs,
            data: data,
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

  dynamic filter({
    required List<Map> list,
    required Map filterCondition,
    required MiCubit cubit,
    required Map? widgetArgs,
    required Map data,
  }) {
    return list.where(
      (element) {
        dynamic resolvedKey = getValue(
            key: filterCondition['mapKey'],
            data: element,
            cubit: cubit,
            widgetArgs: {});
        Map condition = {
          "condition": [
            filterCondition['operator'],
            resolvedKey,
            filterCondition['value'],
          ],
          "true": true,
          "false": false
        };
        var result = resolve(
          condition,
          cubit,
          data,
          widgetArgs,
        );
        return result == true;
      },
    ).toList();
  }
}
