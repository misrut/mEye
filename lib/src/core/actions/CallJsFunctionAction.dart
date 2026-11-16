import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:universal_html/html.dart' as html;
import 'package:universal_html/js.dart' as js;

/// Web only: calls a global JS function (`window[function]`) defined by the
/// host app's web/index.html.
///
/// The function is called as `fn(...args, callId)`. When it finishes, the JS
/// side posts the string `'MI_JS_RESULT:' + JSON.stringify({callId, result})`
/// to `window`; the result
/// is then stored under `resultKey` (if given) and `onCompleteAction` (if
/// given) is invoked. Non-web platforms run
/// `onUnsupportedAction` (if given) instead.
///
/// ```json
/// {
///   "actionType": "callJsFunction",
///   "function": "misrutPhonePeCheckout",
///   "args": ["${phonePeResponse.redirectUrl}"],
///   "resultKey": "${phonePeCheckoutResult}",
///   "onCompleteAction": "paymentStatus",
///   "onErrorAction": "paymentMethod"
/// }
/// ```
class CallJsFunctionAction extends MiAction {
  static const String actionType = 'callJsFunction';

  const CallJsFunctionAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (!kIsWeb) {
      if (action['onUnsupportedAction'] != null) {
        return await cubit.resolveAction(
          action: action['onUnsupportedAction'],
          data: data,
          widgetArgs: widgetArgs,
        );
      }
      return data;
    }

    final String? functionName = resolve(action['function'], cubit, data, widgetArgs);
    final List args = (resolve(action['args'], cubit, data, widgetArgs, deep: true) as List?) ?? const [];

    void complete(dynamic result) {
      if (action['resultKey'] != null) {
        cubit.updateData(
          key: action['resultKey'],
          value: _toDart(result),
          widgetArgs: null,
        );
      }
      if (action['onCompleteAction'] != null) {
        cubit.invokeAction(action: action['onCompleteAction'], widgetArgs: null);
      }
    }

    if (functionName == null || !js.context.hasProperty(functionName)) {
      if (action['onErrorAction'] != null) {
        return await cubit.resolveAction(
          action: action['onErrorAction'],
          data: data,
          widgetArgs: widgetArgs,
        );
      }
      return data;
    }

    final String callId = '${functionName}_${DateTime.now().microsecondsSinceEpoch}';
    late StreamSubscription<html.MessageEvent> sub;
    sub = html.window.onMessage.listen((event) {
      final dynamic raw = event.data;
      const prefix = 'MI_JS_RESULT:';
      if (raw is! String || !raw.startsWith(prefix)) return;
      Map? msg;
      try {
        msg = json.decode(raw.substring(prefix.length)) as Map?;
      } catch (_) {
        return;
      }
      if (msg == null || msg['callId'] != callId) return;
      sub.cancel();
      complete(msg['result']);
    });
    try {
      js.context.callMethod(functionName, [...args, callId]);
    } catch (e) {
      sub.cancel();
      if (action['onErrorAction'] != null) {
        return await cubit.resolveAction(
          action: action['onErrorAction'],
          data: data,
          widgetArgs: widgetArgs,
        );
      }
    }
    return data;
  }

  /// JS strings/numbers/bools arrive as Dart values; a JSON string that holds
  /// an object is decoded so conditions like `${result.STATUS}` work.
  dynamic _toDart(dynamic value) {
    if (value is String && value.startsWith('{')) {
      try {
        return json.decode(value);
      } catch (_) {}
    }
    return value;
  }
}
