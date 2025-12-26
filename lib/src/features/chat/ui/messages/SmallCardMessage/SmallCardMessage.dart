import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';

import 'SmallCardChat.dart';

class SmallCardMessage extends ChatMessageCardList {
  final ParamDeprecated<String, String>? line1;
  final ParamDeprecated<String, String>? line2;
  final ParamDeprecated<String, String>? line3;
  final ParamDeprecated? action;

  @override
  const SmallCardMessage({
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
    required this.line1,
    required this.line2,
    required this.line3,
    required this.action,
  });

  @override
  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
  }) {
    return SmallCardChat(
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
      line1: line1,
      line2: line2,
      line3: line3,
      action: action,
    );
  }
}
