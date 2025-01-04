import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class MerchantCard extends ChatMessageCard {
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
    required super.active,
    required super.action,
  });

  @override
  Widget? buildCardBody(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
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
                    ? data['PRIMARY_ADDRESS'] == null
                        ? const SizedBox.shrink()
                        : SizedBox(
                            width: constraints.maxWidth - 110,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                "${data['PRIMARY_ADDRESS']}",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: resolveColor('t4'),
                                ),
                              ),
                            ),
                          )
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
        );
      },
    );
  }
}
