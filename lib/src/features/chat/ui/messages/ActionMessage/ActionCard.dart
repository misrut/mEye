import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class ActionCard extends ChatMessageCard {
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<bool, bool>? large;
  final ParamDeprecated<bool, bool>? center;
  final ParamDeprecated<int, int>? maxLines;
  final ParamDeprecated<String, String>? textStyle;

  const ActionCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.data,
    required super.active,
    required this.label,
    required this.large,
    required this.center,
    this.maxLines,
    this.textStyle,
    required super.action,
  });

  @override
  Alignment? get cardAlignment {
    return Alignment.center;
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    return MiText.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      text: resolveParamToString(label) ?? '',
      style: resolveParamToString(textStyle) ?? 'bodyLarge',
      maxLines: resolveParam(maxLines) ?? 1,
      color: 'secondary50',
    );
  }
}
