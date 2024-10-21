import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvReadAction extends MiAction {
  static const String actionType = 'envRead';

  const EnvReadAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String envKey = action['envKey'];
    String? envValueStr = dotenv.env[envKey];
    dynamic envValue = envValueStr;
    if (envValueStr != null) {
      if (int.tryParse(envValueStr) != null) {
        envValue = int.parse(envValueStr);
      } else if (double.tryParse(envValueStr) != null) {
        envValue = double.parse(envValueStr);
      }
    }
    if (envValue == null) {
      throw Exception('Environment variable $envKey not found');
    }
    updateValue(
      key: action['key'],
      value: envValue,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
