import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';

class FocusTextFieldAction extends MiAction {
  static const String actionType = "focusTextField";

  const FocusTextFieldAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (action['key'] != null) {
      String textFieldKey = cubit.getTextFieldKey(
        key: action['key'],
        widgetArgs: widgetArgs,
      );
      if (cubit.textFieldFocusNodes.containsKey(textFieldKey)) {
        FocusNode? focusNode = cubit.textFieldFocusNodes[textFieldKey];
        if (kDebugMode) {
          debugPrint('FocusTextFieldAction: canRequestFocus=${focusNode?.canRequestFocus}');
        }
        if (focusNode?.canRequestFocus == true) {
          focusNode?.requestFocus();
        }
      }
    }

    return data;
  }
}
