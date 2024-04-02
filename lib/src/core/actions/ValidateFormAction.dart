import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/exception/ValidationException.dart';

class ValidateFormAction extends MiAction {
  static const String actionType = 'validateForm';

  const ValidateFormAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    if (!cubit.formKey.currentState!.validate()) {
      throw ValidationException();
    }
    return data;
  }
}
