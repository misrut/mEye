import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiRadio extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, String>? value;
  final ParamDeprecated<dynamic, String>? groupValue;
  final ParamDeprecated<dynamic, String>? action;

  const MiRadio({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.value,
    required this.groupValue,
    required this.action,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, state) {
        return SizedBox(
          height: 40,
          width: 40,
          child: FittedBox(
            child: Radio<dynamic>(
              activeColor: resolveParam(color) ?? resolveColor('accent'),
              value: resolveParam(value),
              groupValue: resolveParam(groupValue, root: true),
              onChanged: (newValue) {
                cubit?.invokeAction(
                  action: {
                    "actionType": "updateData",
                    "key": groupValue?.value,
                    "value": value?.value,
                    "keyInRoot": true
                  },
                  widgetArgs: widgetArgs,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
