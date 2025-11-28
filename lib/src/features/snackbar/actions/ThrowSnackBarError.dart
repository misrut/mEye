import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/exception/SnackbarException.dart';

class ThrowSnackBarError extends MiAction {
  static const String actionType = 'throwSnackBarError';

  const ThrowSnackBarError();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? errorCode = action['errorCode'] ?? 'UI-002';
    String? errorMessage = action['message'];
    Object? errorData = action['data'];
    if (errorMessage != null) {
      throw SnackbarException(
          errorCode: errorCode,
          message: errorMessage,
          data: errorData);
    }
    return data;
  }
}
