import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/Message.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderSummaryMessage/OrderSummaryCard.dart';

class OrderSummaryMessage extends Message {
  final Param<dynamic, String>? data;

  @override
  const OrderSummaryMessage({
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
    required this.data,
  });

  @override
  Widget? buildCards({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
  }) {
    return OrderSummaryCard(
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
      action: null,
    );
  }
}
