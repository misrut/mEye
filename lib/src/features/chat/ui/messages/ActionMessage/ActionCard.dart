import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';

class ActionCard extends BaseMessageCard {
  final Param<String, String>? label;
  final Param<bool, bool>? large;
  final Param<bool, bool>? center;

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
    required super.constraints,
    required super.active,
    required this.label,
    required this.large,
    required this.center,
    required super.action,
  });

  @override
  double? get cardWidth {
    return (resolveParam(large) ?? false)
        ? constraints.maxWidth
        : constraints.maxWidth / 2 - 5;
  }

  @override
  Alignment? get cardAlignment {
    return Alignment.center;
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    return Text(
      resolveParamToString(label) ?? '',
      textAlign:
          (resolveParam(center) ?? true) ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontSize: 15,
        color: active ? onCardColor : resolveColor('t4'),
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
