import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:universal_html/js.dart' as js;

class CaptureBrowserData extends MiAction {
  static const String actionType = 'captureBrowserData';

  const CaptureBrowserData();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String? userAgent = js.context['userAgent'];
    String? fingerprint = js.context['fingerprint'];
    print(fingerprint);
    print(userAgent);
    
    if (userAgent is String) {
      String uAgentKey = action['userAgentKey'];
      updateValue(
        key: uAgentKey,
        value: userAgent,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    if (fingerprint is String) {
      String fPrintKey = action['fingerprintKey'];
      updateValue(
        key: fPrintKey,
        value: fingerprint,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    return data;
  }
}
