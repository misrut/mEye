import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';

class ActionCard extends BaseMessageCard {
  final Param<String, String>? label;
  final Param<bool, bool>? large;
  final Param<bool, bool>? center;
  final Param? action;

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
    required this.action,
  });

  @override
  Widget? buildWidget(BuildContext context) {
    return GestureDetector(
      onTap: !active
          ? null
          : () {
              if (data == null) {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: {},
                );
              } else {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: widgetArgs,
                );
              }
            },
      child: Container(
        width: (resolveParam(large) ?? true)
            ? constraints.maxWidth
            : constraints.maxWidth / 2 - 5,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          // border: Border.all(
          //   color: resolveColor('secondaryContainer') ?? Colors.black,
          //   width: 1.3,
          // )
          boxShadow: [
              BoxShadow(
                color: CustomTheme.cardShadow,
                blurRadius: 15,
                offset: const Offset(4, 4),
              ),
            ],
        ),
        child: Text(
          resolveParamToString(label) ?? '',
          textAlign: (resolveParam(center) ?? true)
              ? TextAlign.center
              : TextAlign.left,
          style: TextStyle(
            fontSize: 15,
            color: active ? resolveColor('darkAccent') : resolveColor('t4'),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
