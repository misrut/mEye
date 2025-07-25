import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ActionMessage/ActionCard.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';

class ActionMessage extends ChatMessageCardList {
  final Param<String, String>? label;
  final Param<bool, bool>? large;
  final Param<bool, bool>? center;
  final Param? action;
  final Param<int, int>? maxLines;
  final Param<String, String>? textStyle;

  @override
  const ActionMessage({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.index,
    required super.text,
    required super.profilePhoto,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required super.data,
    required this.label,
    required this.large,
    required this.center,
    required this.action,
    this.maxLines,
    this.textStyle,
  });

  @override
  int get crossAxisCount => 2;

  @override
  dynamic getData() {
    var resolvedActions = resolveParam(actions);
    if (resolvedActions is List) {
      for (var e in resolvedActions) {
        e['CUSTOM_ACTION_BUTTON'] = true;
      }
      return resolvedActions;
    }
    var resolvedData = resolveParam(data);
    if (resolvedData != null) {
      return resolvedData;
    }
    return null;
  }

  @override
  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
  }) {
    if (data['CUSTOM_ACTION_BUTTON'] == true) {
      return ActionCard(
        cubit: cubit,
        widgetArgs: widgetArgs,
        padding: padding,
        margin: margin,
        alignment: alignment,
        color: color,
        width: width,
        height: height,
        data: data,
        active: active,
        label: Param(data['label']),
        large: Param(data['large']),
        center: Param(data['center']),
        action: Param(data['action']),
        maxLines: Param(data['maxLines']),
        textStyle: Param(data['textStyle']),
      );
    }
    return ActionCard(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: padding,
      margin: margin,
      alignment: alignment,
      color: color,
      width: width,
      height: height,
      data: data,
      active: active,
      label: label,
      large: large,
      center: center,
      action: action,
    );
  }
}
