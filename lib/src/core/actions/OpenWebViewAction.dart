import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiWebView/MiWebView.dart';

class OpenWebViewAction extends MiAction {
  static const String actionType = 'openWebView';

  const OpenWebViewAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String url = resolve(action['url'], cubit, data, widgetArgs);
    Navigator.push(
      cubit.context,
      MaterialPageRoute(
        builder: (context) => MiWebViewWidget(
          cubit: cubit,
          url: url,
          onCloseAction: action['onCloseAction'],
          onCloseDataKey: action['onCloseDataKey'],
          javascriptHandlers: action['javascriptHandlers'] ?? [],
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
