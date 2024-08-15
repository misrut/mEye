import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';

class ScannerAction extends MiAction {
  static const String actionType = 'scanner';

  const ScannerAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    BuildContext context = cubit.context;
    // Start the barcode scanner
    var res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SimpleBarcodeScannerPage(),
      ),
    );
    if (res is String) {
      String resultKey = action['result'];
      updateValue(
        key: resultKey,
        value: res,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return data;
  }
}