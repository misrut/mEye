import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiCheckbox extends MiStatelessWidget {
  final Param<bool, String>? value;
  final Param<String, String>? label;
  final Param<dynamic, String>? action;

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
