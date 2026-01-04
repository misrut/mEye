import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class CustomCardChat extends ChatMessageCard {
  final ParamDeprecated<Widget, Map>? childComponent;

  const CustomCardChat({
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
    required this.childComponent,
    required super.action,
  });

  @override
  Widget? buildCardBody(BuildContext context) {
    if (resolveParam(childComponent) == null) {
      return null;
    }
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
      child: resolveParam(childComponent),
    );
  }
}
