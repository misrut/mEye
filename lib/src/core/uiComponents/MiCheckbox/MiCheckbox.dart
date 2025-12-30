import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiCheckbox extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<bool, String>? value;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated? action;

  @override
  String get componentName => 'checkbox';

  const MiCheckbox({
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
    required this.label,
    required this.action,
  });

  MiCheckbox.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? value,
    String? label,
    dynamic action,
  })  : value = ParamDeprecated(value),
        label = ParamDeprecated(label),
        action = ParamDeprecated(action),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    if (resolveParam(value) == null && value?.value != null) {
      cubit?.updateData(
        key: value?.value,
        value: false,
        widgetArgs: widgetArgs,
      );
    }
    Widget checkbox = SizedBox(
      height: 40,
      width: 40,
      child: FittedBox(
        child: Checkbox(
          activeColor: resolveParam(color) ?? resolveColor('accent'),
          value: resolveParam(value) ?? false,
          onChanged: (newValue) {
            if (newValue != null) {
              cubit?.invokeAction(
                action: [
                  {
                    "actionType": "updateData",
                    "key": value?.value,
                    "value": newValue,
                  },
                  resolveParam(action),
                ],
                widgetArgs: widgetArgs,
              );
            }
          },
        ),
      ),
    );
    if (resolveParam(label) == null) {
      return checkbox;
    }
    return GestureDetector(
      onTap: () {
        cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": value?.value,
              "value": !(resolveParam(value) ?? false),
            },
            resolveParam(action),
          ],
          widgetArgs: widgetArgs,
        );
      },
      child: Row(
        children: [
          checkbox,
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              resolveParam(label) ?? "",
              softWrap: true,
              style: TextStyle(
                color: resolveColor('t1'),
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
