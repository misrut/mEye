import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class CopyAction extends MiAction {
  static const String actionType = 'copyToClipboard';

  const CopyAction();

  @override
  FutureOr<Map<String, dynamic>> execute(
    MiCubit<MiState> cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String? copyText = resolve(action['copyText'], cubit, data, widgetArgs);
    await Clipboard.setData(ClipboardData(text: copyText ?? "")).then((_) {
      // ScaffoldMessenger.of(cubit.context).showSnackBar(
      //     const SnackBar(content: Text('Copied to your clipboard !')));
      Fluttertoast.showToast(
        msg: "Copied to clipboard !",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.SNACKBAR,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black.withOpacity(0.6),
        textColor: Colors.white,
        fontSize: 12,
      );
    });
    return data;
  }
}
