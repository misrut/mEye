import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/features/chat/helpers/ChatMessageCardHelper.dart';

class ChatMessageCard extends MiStatelessWidgetDeprecated {
  final dynamic data;
  final ParamDeprecated? action;
  final bool active;

  const ChatMessageCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.data,
    required this.action,
    required this.active,
  });

  Color? get cardColor {
    return resolveColor(ChatMessageCardHelper.cardColor(active));
  }

  Color? get onCardColor {
    return resolveColor(ChatMessageCardHelper.onCardColor(active));
  }

  List<BoxShadow>? get cardShadow {
    return ChatMessageCardHelper.cardShadow;
  }

  bool get hasBorder {
    return ChatMessageCardHelper.hasBorder;
  }

  Border? get cardBorder {
    return ChatMessageCardHelper.cardBorder(
      hasBorder: hasBorder,
      active: active,
      cubit: cubit!,
    );
  }

  EdgeInsets? get cardPadding {
    if (padding != null) return resolveParam(padding);
    return ChatMessageCardHelper.cardPadding;
  }

  Alignment? get cardAlignment {
    return ChatMessageCardHelper.cardAlignment;
  }

  dynamic getData() {}

  @override
  Widget? buildWidget(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: GestureDetector(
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
          padding: cardPadding,
          alignment: cardAlignment,
          constraints: const BoxConstraints(maxWidth: 412),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: cardBorder,
            boxShadow: cardShadow,
          ),
          child: buildCardBody(context),
        ),
      ),
    );
  }

  Widget? buildCardBody(BuildContext context) {
    return null;
  }
}
