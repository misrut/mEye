import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MerchantCard extends BaseMessageCard {
  final Param? action;

  const MerchantCard({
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
    return GestureDetector(
      onTap: !active
          ? null
          : () {
              if (resolveParam(action) != null) {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: widgetArgs,
                );
              }
            },
      child: Container(
        width: constraints.maxWidth,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
              BoxShadow(
                color: CustomTheme.cardShadow,
                blurRadius: 15,
                offset: const Offset(4, 4),
              ),
            ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            data['MERCH_LOGO_PATH'] == null
                ? const SizedBox.shrink()
                : Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: resolveColor('white'),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    height: 36,
                    width: 36,
                    margin: const EdgeInsets.only(right: 12),
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: data['MERCH_LOGO_PATH'],
                    ),
                  ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth - 110,
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      data['MERCH_NAME'],
                      style: TextStyle(
                        fontSize: 16,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                data['ADDR_LN_2'] == null && data['CITY'] == null
                    ? const SizedBox.shrink()
                    : SizedBox(
                        width: constraints.maxWidth - 110,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            "${data['ADDR_LN_2']}, ${data['CITY']}",
                            style: TextStyle(
                              fontSize: 14,
                              color: resolveColor('t4'),
                            ),
                          ),
                        ),
                      ),
              ],
            ),
            const Spacer(),
            InkWell(
              child: Icon(
                Icons.push_pin,
                size: 24,
                color: active ? resolveColor('accent') : resolveColor('t3'),
              ),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
