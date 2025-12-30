import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:percent_indicator/percent_indicator.dart';

class MiProgressBar extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<double, num>? filledPercent;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<double, num>? lineHeight;
  final ParamDeprecated<Color, String>? backgroundColor;
  final ParamDeprecated<Color, String>? progressColor;
  final ParamDeprecated<double, num>? leadingValue;
  final ParamDeprecated<double, num>? trailingValue;
  final ParamDeprecated<String, String>? center;
  final ParamDeprecated<bool, bool>? animation;

  const MiProgressBar(
      {super.key,
      required super.cubit,
      required super.widgetArgs,
      required super.padding,
      required super.margin,
      required super.alignment,
      required super.color,
      required super.width,
      required super.height,
      required this.filledPercent,
      required this.label,
      required this.lineHeight,
      required this.backgroundColor,
      required this.progressColor,
      required this.trailingValue,
      required this.leadingValue,
      required this.center,
      required this.animation});

  double calculateFilledPercentage(
      double? leadingValue, double? trailingValue) {
    if (leadingValue == null ||
        trailingValue == null ||
        trailingValue == 0 ||
        leadingValue == 0) {
      return 0.0; // Set filled percentage to 0 if leadingValue is 0 or trailingValue is invalid
    }
    double filledPercentage = leadingValue / trailingValue;
    return filledPercentage.clamp(0.0, 1.0);
  }

  @override
  Widget buildWidget(BuildContext context) {
    // Resolve leading and trailing values
    final double? leading = resolveParam(leadingValue);
    final double? trailing = resolveParam(trailingValue) ??
        1.0; // Default to 1.0 to avoid division by zero

    // Calculate the filled percentage
    final double filledPercentage =
        calculateFilledPercentage(leading, trailing);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LinearPercentIndicator(
              width: screenWidth, // Dynamic width based on 80% of screen width
              lineHeight: resolveParam(lineHeight) ?? 24.0,
              percent: filledPercentage,
              backgroundColor: resolveParam(backgroundColor) ?? Colors.grey,
              progressColor: resolveParam(progressColor) ?? Colors.green,
              animation: resolveParam(animation) ?? true,
              animationDuration: 1000,
              center: Text(resolveParam(center) ?? ''),
              barRadius: const Radius.circular(16),
              padding: EdgeInsets.zero,
            ),
          ],
        );
      }
    );
  }
}
