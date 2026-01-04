import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/Message.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderSummaryMessage/OrderSummaryCard.dart';

class OrderSummaryMessage extends Message {
  final ParamDeprecated<dynamic, String>? data;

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
    required super.profilePhoto,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required this.data,
  });

  @override
  Widget? buildCards({
    required BuildContext context,
    required bool active,
  }) {
    return OrderSummaryCardBody.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: {
        "padding": padding,
        "margin": margin,
        "alignment": alignment,
        "color": color,
        "width": width,
        "height": height,
        "data": data?.value,
        "active": active,
        "index": index,
      },
    ));
  }
}
