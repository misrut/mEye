import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class AddressMessageCard extends ChatMessageCard {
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
    required super.active,
    required super.action,
  });

  @override
  Widget? buildCardBody(BuildContext context) {
    Map? address;
    if (data is Map) {
      address = data;
    } else if (data is ParamDeprecated) {
      address = resolveParam(data);
    } else {
      // address = resolve
    }
    if (address == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        address['ADDR_TYPE'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: address['ADDR_TYPE'],
                  style: 'titleMedium',
                  color: 'secondary',
                ),
              )
            : const SizedBox.shrink(),
        address['ADDR_NAME'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: address['ADDR_NAME'],
                  style: 'bodyLarge',
                  color: 't1',
                ),
              )
            : const SizedBox.shrink(),
        address['ADDR_LN_1'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "${address['ADDR_LN_1']},",
                  style: 'bodyMedium',
                  color: 't4',
                ),
              )
            : const SizedBox.shrink(),
        address['ADDR_LN_2'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "${address['ADDR_LN_2']},",
                  style: 'bodyMedium',
                  color: 't4',
                ),
              )
            : const SizedBox.shrink(),
        address['ADDR_LN_3'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "${address['ADDR_LN_3']},",
                  style: 'bodyMedium',
                  color: 't4',
                ),
              )
            : const SizedBox.shrink(),
        address['POSTAL_CODE'] != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "${address['POSTAL_CODE']}",
                  style: 'bodyMedium',
                  color: 't4',
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
