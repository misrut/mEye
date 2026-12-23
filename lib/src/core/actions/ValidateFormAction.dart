import 'package:flutter/widgets.dart';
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
    // "target": "sheet" validates the open bottom sheet that was shown with "form": true; otherwise the page form.
    final bool isSheet = action['target'] == 'sheet';
    final FormState? form =
        isSheet ? cubit.formKeySheet.currentState : cubit.formKey.currentState;
    if (isSheet && form == null) {
      // No form sheet is open, so there is nothing to validate.
      return data;
    }
    if (!form!.validate()) {
      throw ValidationException();
    }
    return data;
  }
}
