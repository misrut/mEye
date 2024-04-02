import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageList.dart';

import 'AddressMessageCard.dart';

class AddressMessage extends BaseMessageList {
  final Param? action;

  @override
  const AddressMessage({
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
    required this.action,
  });

  @override
  int get defaultInitialCount => 3;

  @override
  int get defaultIncrementCount => 3;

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
    return AddressMessageCard(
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
      action: action,
    );
  }
}
