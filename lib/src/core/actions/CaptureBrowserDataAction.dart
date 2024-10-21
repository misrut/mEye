import 'package:fk_user_agent/fk_user_agent.dart';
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
    // Cast the Object? values from js.context to String?
    String? userAgent = js.context['userAgent'] as String?;
    String? fingerprint = js.context['fingerprint'] as String?;

    print('Fingerprint: $fingerprint');
    print('User-Agent: $userAgent');

    if (userAgent != null) {
      String userAgentKey = action['userAgentKey'] ?? 'userAgent';
      updateValue(
        key: userAgentKey,
        value: userAgent,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    if (fingerprint != null) {
      String fingerprintKey = action['fingerprintKey'] ?? 'fingerprint';
      updateValue(
        key: fingerprintKey,
        value: fingerprint,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    return data;
  }
}
