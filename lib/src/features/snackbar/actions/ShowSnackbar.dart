import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ShowSnackbarAction extends MiAction {
  static const String actionType = 'showSnackbar';

  const ShowSnackbarAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? message = resolve(action['message'], cubit, data, widgetArgs);
    if (message != null) {
      Color? Function(String?) resolveColor = cubit.themeRepository.helper.get;
      ScaffoldMessenger.of(cubit.context).clearSnackBars();
      ScaffoldMessenger.of(cubit.context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(
              fontSize: action['fontSize'] ?? 16,
              color: resolveColor(action['textColor']) ?? Colors.black,
            ),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor:
              resolveColor(action['backgroundColor']) ?? Colors.white,
          duration: action['duration'] ?? const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          action: action['actionButton'] != null
              ? SnackBarAction(
                  label: action['actionButton']['label'] ?? 'OK',
                  textColor:
                      resolveColor(action['actionButton']['textColor'] ?? 'primary'),
                  onPressed: () {
                    cubit.invokeAction(action: action['actionButton']['action'], widgetArgs: widgetArgs);
                  },
                )
              : null,
        ),
      );
    }
    return data;
  }
}
