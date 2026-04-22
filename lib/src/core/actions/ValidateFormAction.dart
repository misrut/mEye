import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/exception/ValidationException.dart';

class ValidateFormAction extends MiAction {
  static const String actionType = 'validateForm';

  const ValidateFormAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (!cubit.formKey.currentState!.validate()) {
      throw ValidationException();
    }
    return data;
  }
}
