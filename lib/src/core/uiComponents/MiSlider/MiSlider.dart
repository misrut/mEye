import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiSlider extends MiStatelessWidget {
  final Param<double, num>? min;
  final Param<double, num>? max;
  final Param<double, String>? value;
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
  final double stateValue = 10;
  @override
  Widget? buildWidget(BuildContext context) {
    return Column(
      children: [
        MiSliderState(
          min: resolveParam(min) ?? 0,
          max: resolveParam(max) ?? 100,
          value: resolveParam(value) ?? 0,
          valueKey: value?.value ?? '',
          divisions: resolveParam(divisions) ?? 10,
          label: resolveParam(label) ?? '',
          key: key,
          cubit: cubit,
          widgetArgs: widgetArgs,
        ),
      ],
    );
  }
}

class MiSliderState extends StatefulWidget {
  final double min;
  final double max;
  final double value;
  final String valueKey;
  final int divisions;
  final String label;
  final MiCubit? cubit;
  final Map<String, dynamic>? widgetArgs;

  const MiSliderState(
      {super.key,
      required this.min,
      required this.max,
      required this.value,
      required this.valueKey,
      required this.divisions,
      required this.label,
      this.cubit,
      this.widgetArgs});

  @override
  State<MiSliderState> createState() => _MiSliderStateState();
}

class _MiSliderStateState extends State<MiSliderState> {
  double stateValue = 0;
  @override
  void initState() {
    super.initState();
    stateValue = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    return Slider(
      value: stateValue,
      min: widget.min,
      max: widget.max,
      divisions: widget.divisions,
      label: widget.label,
      onChanged: (newValue) async {
        setState(() {
          stateValue = newValue;
        });
        widget.cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": widget.valueKey,
              "value": newValue,
            },
          ],
          widgetArgs: widget.widgetArgs,
        );
      },
    );
  }
}
