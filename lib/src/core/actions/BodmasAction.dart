import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class BodmasAction extends MiAction {
  static const String actionType = 'BODMAS';

  const BodmasAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    List equation = action['equation'];
    List<dynamic> params = equation
        .map((e) => e is String
            ? DataUtil.getValue(
                key: e,
                data: data,
                extraArgs: widgetArgs,
                context: cubit.context)
            : e)
        .toList();
    String operator = params.removeAt(0);
    num result = _getResultOfEquation(operator, params);
    DataUtil.updateValue(
      key: action['result'],
      value: result,
      data: data,
      extraArgs: widgetArgs,
    );
    return data;
  }

  static num _getResultOfEquation(String operator, List<dynamic> params) {
    List<num> paramsFinal = params.map((e) => (e is num) ? e : 0).toList();
    return switch (operator) {
      '+' => paramsFinal[0] + paramsFinal[1],
      '-' => paramsFinal[0] - paramsFinal[1],
      '*' => paramsFinal[0] * paramsFinal[1],
      '/' => paramsFinal[0] / paramsFinal[1],
      _ => throw MiException(errorCode: ''),
    };
  }
}
