import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class StringManipulatorAction extends MiAction {
  static const String actionType = 'manipulateString';

  const StringManipulatorAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String? string = resolve(action['string'], cubit, data, widgetArgs);
    String? pattern = action['pattern'];
    if (string != null) {
      var result = switch (action['method']) {
        'split' => split(
            string: string,
            pattern: pattern,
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
}
