import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageList.dart';

import 'CustomCard.dart';

class CardMessage extends BaseMessageList {
  final Param<String, String>? line1;
  final Param<String, String>? line2;
  final Param<String, String>? line3;
  final Param? action;

  @override
  const CardMessage({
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
    required this.line1,
    required this.line2,
    required this.line3,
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
  Widget? buildCard({
    required dynamic data,
    required Map<String, dynamic> widgetArgs,
    required BoxConstraints constraints,
    required bool active,
  }) {
    return CustomCard(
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
      line1: line1,
      line2: line2,
      line3: line3,
      action: action,
    );
  }
}
