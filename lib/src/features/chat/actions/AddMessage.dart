import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/MiException.dart';

class AddMessageAction extends MiAction {
  static const String actionType = 'addMessage';

  const AddMessageAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    Map message = {};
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
          Map? errorHandling = action['errorHandling'];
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
    message = Map.from(resolve(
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
    Map? newWidgetArgs =
        Map.from(widgetArgs ?? {});
    Map? resolvedMessage;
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
      resolvedMessage = Map.from(message);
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
