import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class StringManipulatorAction extends MiAction {
  static const String actionType = 'manipulateString';

  const StringManipulatorAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    var result = switch (action['method']) {
      'split' => split(
          string: resolve(action['string'], cubit, data, widgetArgs),
          pattern: action['pattern'],
        ),
      'iterateAndAppend' => iterateAndAppend(
          cubit: cubit,
          list: resolve(action['list'], cubit, data, widgetArgs),
          itemKey: action['itemKey'],
          initialString:
              resolve(action['initialString'], cubit, data, widgetArgs),
          seperator: resolve(action['seperator'], cubit, data, widgetArgs),
        ),
      'trim' => trim(
        string: resolve(action['string'], cubit, data, widgetArgs),
      ),
      _ => null
    };
    updateValue(
      key: action['result'],
      value: result,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }

  dynamic split({
    required String? string,
    String? pattern,
  }) {
    if (string == null) return null;
    return string.split(pattern ?? ' ');
  }

  dynamic iterateAndAppend({
    required MiCubit cubit,
    required List list,
    required String? itemKey,
    required String? initialString,
    required String? seperator,
  }) {
    String finalStr = initialString ?? '';
    for (var element in list) {
      if (itemKey != null && element is Map) {
        element =
            getValue(key: itemKey, data: element, cubit: cubit, widgetArgs: {});
      }
      if (element is String) {
        finalStr += "${seperator ?? " "}$element";
      }
    }
    return finalStr;
  }

  dynamic trim({
    required String? string,
  }) {
    if (string == null) return null;
    return string.trim();
  }
}
