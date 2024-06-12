import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';
import 'package:misrut_core/src/theme/theme.dart';

class CategoryCard extends BaseMessageCard {
  final Param? action;

  const CategoryCard({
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
                blurRadius: 15,
                offset: const Offset(4, 4),
              ),
            ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            data['MERCH_NAME'] == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        data['MERCH_LOGO_PATH'] == null
                            ? const SizedBox.shrink()
                            : Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: resolveColor('white'),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                height: 28,
                                width: 28,
                                margin: const EdgeInsets.only(right: 8),
                                child: MiNetworkImage.internal(
                                  cubit: cubit,
                                  widgetArgs: widgetArgs,
                                  imageUrl: data['MERCH_LOGO_PATH'],
                                ),
                              ),
                        Text(
                          data['MERCH_NAME'] ?? '',
                          style: TextStyle(
                            fontSize: 16,
                            color: resolveColor('t1'),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
            data['CAT_NAME'] != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      data['CAT_NAME'] ?? '',
                      style: TextStyle(
                        fontSize: 18,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w600,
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
