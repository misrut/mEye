import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiWebView/MiWebView.dart';

class OpenWebViewAction extends MiAction {
  static const String actionType = 'openWebView';

  const OpenWebViewAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? url = resolve(action['url'], cubit, data, widgetArgs);
    String? html = resolve(action['html'], cubit, data, widgetArgs);
    String decodedStringHtml = '';
    if (html != null && html.isNotEmpty) {
      List<int> decodedBytesHtml = base64.decode(html);
      decodedStringHtml = utf8.decode(decodedBytesHtml);
    }
    Navigator.push(
      cubit.context,
      MaterialPageRoute(
        builder: (context) => MiWebViewWidget(
          cubit: cubit,
          url: url,
          html: decodedStringHtml,
          onCloseAction: action['onCloseAction'],
          onCloseDataKey: action['onCloseDataKey'],
          javascriptHandlers: action['javascriptHandlers'] ?? [],
          webEventListeners: action['webEventListeners'] ?? [],
        ),
      ),
    );
    // if (action['onCloseAction'] != null) {
    //   data = await cubit.resolveAction(
    //     action: action['onCloseAction'],
    //     data: data,
    //     widgetArgs: widgetArgs,
    //   );
    // }
    return data;
  }
}
