import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';

import 'AddressMessageCard.dart';

class AddressMessage extends ChatMessageCardList {
  final ParamDeprecated? action;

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
    required super.profilePhoto,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required super.data,
    required this.action,
  });

  @override
  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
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
      active: active,
      action: action,
    );
  }
}
