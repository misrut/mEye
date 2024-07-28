import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiSlider extends MiStatelessWidget {
  final Param<double, num>? min;
  final Param<double, num>? max;
  final Param<double, num>? value;
  final Param<int, int>? divisions;
  final Param<String, String>? label;

  const MiSlider({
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
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
  });

  @override
  Widget? buildWidget(BuildContext context) {
    if (resolveParam(value) == null && value?.value != null) {
      cubit?.updateData(
        key: value?.value,
        value: false,
        widgetArgs: widgetArgs,
      );
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              resolveParam(label)?.toString() ?? 'Loan (In Months)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              resolveParam(value)?.toString() ?? '',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider(
          value: resolveParam(value) ?? 0,
          max: resolveParam(max) ?? 100,
          min: resolveParam(min) ?? 0,
          divisions: resolveParam(divisions) ?? 10,
          label: resolveParam(value)?.round().toString(),
          onChanged: (newValue) {
            cubit?.invokeAction(
              action: [
                {
                  "actionType": "updateData",
                  "key": value?.value,
                  "value": newValue,
                },
              ],
              widgetArgs: widgetArgs,
            );
          },
        ),
      ],
    );
  }
}
