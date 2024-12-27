import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiContainer extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Widget, Map>? child;
  final ParamDeprecated<double, num>? borderRadius;

  const MiContainer({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.child,
    required this.borderRadius,
  });

  MiContainer.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Widget? child,
    num? borderRadius,
  })  : child = ParamDeprecated(child),
        borderRadius = ParamDeprecated(borderRadius, DoubleHelper.get),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        return Container(
          padding: resolveParam(padding),
          margin: resolveParam(margin),
          alignment: resolveParam(alignment),
          width: resolveParam(width),
          height: resolveParam(height),
          decoration: BoxDecoration(
            color: resolveParam(color),
            borderRadius:
                BorderRadius.circular(resolveParam(borderRadius) ?? 0),
          ),
          child: resolveParam(child) ?? const SizedBox.shrink(),
        );
      },
    );
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return null;
  }
}
