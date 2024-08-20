import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';
import 'package:misrut_core/src/theme/theme.dart';

class AddressMessageCard extends BaseMessageCard {
  final Param? action;

  const AddressMessageCard({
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
    required this.action,
  });

  @override
  Widget? buildWidget(BuildContext context) {
    Map? address;
    if (data is Map) {
      address = data;
    } else if (data is Param) {
      address = resolveParam(data);
    } else {
      // address = resolve
    }
    if (address == null) {
      return const SizedBox.shrink();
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
      child: Container(
        width: constraints.maxWidth,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
                  BoxShadow(
                    color: CustomTheme.cardShadow,
                    blurRadius: 14,
                    offset: const Offset(2, 2),
                  ),
                ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            address['ADDR_TYPE'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      address['ADDR_TYPE'],
                      style: TextStyle(
                        fontSize: 16,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            address['ADDR_NAME'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      address['ADDR_NAME'],
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            address['ADDR_LN_1'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: Text(
                      "${address['ADDR_LN_1']},",
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t4'),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            address['ADDR_LN_2'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: Text(
                      "${address['ADDR_LN_2']},",
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t4'),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            address['ADDR_LN_3'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: Text(
                      "${address['ADDR_LN_3']},",
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t4'),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            address['POSTAL_CODE'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: Text(
                      "${address['POSTAL_CODE']}",
                      style: TextStyle(
                        fontSize: 14,
                        color: resolveColor('t4'),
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
