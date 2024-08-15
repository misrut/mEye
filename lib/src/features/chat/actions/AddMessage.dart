import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/MiException.dart';

class AddMessageAction extends MiAction {
  static const String actionType = 'addMessage';

  const AddMessageAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    Map<String, dynamic> message = {};
    dynamic apiAction = action['apiCall'];
    if (apiAction != null) {
      try {
        data = await cubit.resolveAction(
          action: apiAction,
          data: data,
          widgetArgs: widgetArgs,
        );
      } catch (e) {
        if (e is MiException) {
          Map<String, dynamic>? errorHandling = action['errorHandling'];
          if (errorHandling?[e.errorCode] != null) {
            dynamic errorAction = errorHandling![e.errorCode];
            action['errorAction'] = errorAction;
            if (e.data is Map) {
              action['errorData'] = e.data;
            }
            return data;
          }
        }
        return data;
      }
    }
    message = Map<String, dynamic>.from(resolve(
        action['message'], cubit, data, widgetArgs,
        canReturnNull: true));
    List messages = (getValue(
              key: "\${_MESSAGES}",
              data: data,
              widgetArgs: {},
              cubit: cubit,
            ) as List? ??
            [])
        .toList();
    if (message['sentByClient'] != true) {
      messages.removeLast();
    }
    int index = messages.length;
    message['index'] = index;
    if (message['delay'] == null && message['sentByClient'] != true) {
      message['delay'] = 400;
    }
    Map<String, dynamic>? newWidgetArgs =
        Map<String, dynamic>.from(widgetArgs ?? {});
    Map<String, dynamic>? resolvedMessage;
    message['canUpdate'] ??= false;
    if (message['canUpdate'] != true) {
      for (var e in message.entries) {
        if (e.value is String && (e.value as String).startsWith('\$')) {
          message[e.key] = getValue(
                key: e.value,
                cubit: cubit,
                data: data,
                widgetArgs: widgetArgs,
              ) ??
              e.value;
        }
      }
      resolvedMessage = Map<String, dynamic>.from(message);
      if (message['data'] != null) {
        newWidgetArgs = {
          "keys": [
            "\${_MESSAGES}",
            "\${[$index]}",
            "\${data}",
          ]
        };
        resolvedMessage["data"] = "\${this}";
      }
    }
    Widget? messageUI =
        cubit.miFactory.build(resolvedMessage ?? message, cubit, newWidgetArgs);
    if (messageUI != null) {
      // error prone
      action['messageUI'] = messageUI;
      messages.add(message);
      updateValue(
        key: "\${_MESSAGES}",
        value: messages,
        data: data,
        widgetArgs: {},
      );
    }
    action['resolvedMessage'] = message;
    return data;
  }
}
