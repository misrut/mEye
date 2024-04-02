import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ActionMessage/ActionCard.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageList.dart';

class ActionMessage extends BaseMessageList {
  final Param<String, String>? label;
  final Param<bool, bool>? large;
  final Param<bool, bool>? center;
  final Param? action;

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
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required super.data,
    required super.initialCount,
    required super.incrementCount,
    required this.label,
    required this.large,
    required this.center,
    required this.action,
  });

  @override
  int get defaultInitialCount => 4;

  @override
  int get defaultIncrementCount => 4;

  @override
  double get spacing => 10;

  @override
  double get runSpacing => 10;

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
    required Map<String, dynamic> widgetArgs,
    required BoxConstraints constraints,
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
        constraints: constraints,
        active: active,
        label: Param(data['label']),
        large: Param(data['large']),
        center: Param(data['center']),
        action: Param(data['action']),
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
      constraints: constraints,
      active: active,
      label: label,
      large: large,
      center: center,
      action: action,
    );
  }
}
