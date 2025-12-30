import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/AxisHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiDivider extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Axis, String>? direction;
  final ParamDeprecated<double, num>? thickness;
  final ParamDeprecated<bool, bool>? dotted;
  final ParamDeprecated<double, num>? dashLength;
  final ParamDeprecated<double, num>? dashGapLength;

  const MiDivider({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.direction,
    required this.thickness,
    required this.dotted,
    required this.dashLength,
    required this.dashGapLength,
  });

  MiDivider.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? direction,
    num? thickness,
    bool? dotted,
    num? dashLength,
    num? dashGapLength,
  })  : direction = ParamDeprecated(direction, AxisHelper.get),
        thickness = ParamDeprecated(thickness, DoubleHelper.get),
        dotted = ParamDeprecated(dotted),
        dashLength = ParamDeprecated(dashLength, DoubleHelper.get),
        dashGapLength = ParamDeprecated(dashGapLength, DoubleHelper.get),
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
    if (resolveParam(dotted) == true) {
      return DottedLine(
        direction: resolveParam(direction) ?? Axis.horizontal,
        dashColor: resolveParam(color) ?? Colors.black,
        dashGapLength: resolveParam(dashGapLength) ?? 4,
        dashLength: resolveParam(dashLength) ?? 4,
      );
    }
    return Divider(
      color: resolveParam(color) ?? Colors.black,
      thickness: resolveParam(thickness) ?? 1,
    );
  }
}
