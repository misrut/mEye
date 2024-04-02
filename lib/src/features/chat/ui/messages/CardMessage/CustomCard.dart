import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';

class CustomCard extends BaseMessageCard {
  final Param<String, String>? line1;
  final Param<String, String>? line2;
  final Param<String, String>? line3;
  final Param? action;

  const CustomCard({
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
    required this.line1,
    required this.line2,
    required this.line3,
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
        width: constraints.maxWidth,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            resolveParamToString(line1) != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      resolveParamToString(line1) ?? '',
                      style: TextStyle(
                        fontSize: 18,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            resolveParamToString(line2) != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      resolveParamToString(line2) ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            resolveParamToString(line3) != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      resolveParamToString(line3) ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t3'),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
