import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class BodmasAction extends MiAction {
  static const String actionType = 'BODMAS';

  const BodmasAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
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
