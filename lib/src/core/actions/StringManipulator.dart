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
    String? string = resolve(action['string'], cubit, data, widgetArgs);
    String? pattern = action['pattern'];
    if (string != null) {
      var result = switch (action['method']) {
        'split' => split(
            string: string,
            pattern: pattern,
          ),
        'iterateAndAppend' => iterateAndAppend(
            cubit: cubit,
            list: resolve(action['list'], cubit, data, widgetArgs),
            key: action['key'],
            initialString:
                resolve(action['initialString'], cubit, data, widgetArgs),
            seperator: resolve(action['seperator'], cubit, data, widgetArgs),
          ),
        _ => null
      };
      updateValue(
        key: action['result'],
        value: result,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return data;
  }

  dynamic split({
    required String string,
    String? pattern,
  }) {
    return string.split(pattern ?? ' ');
  }

  dynamic iterateAndAppend({
    required MiCubit cubit,
    required List list,
    required String? key,
    required String? initialString,
    required String? seperator,
  }) {
    String finalStr = initialString ?? '';
    for (var element in list) {
      if (key != null && element is Map) {
        element =
            getValue(key: key, data: element, cubit: cubit, widgetArgs: {});
      }
      if (element is String) {
        finalStr += "${seperator ?? " "}$element";
      }
    }
    return finalStr;
  }
}
