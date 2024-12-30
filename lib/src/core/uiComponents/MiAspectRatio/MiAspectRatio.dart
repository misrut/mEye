import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiAspectRatio extends MiStatelessWidget {
  final Param<Widget, Map>? child;
  final Param<double, num>? aspectRatio;

  const MiAspectRatio({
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
    required this.aspectRatio,
  });

  MiAspectRatio.internal({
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
    double? aspectRatio,
  })  : child = Param(child),
        aspectRatio = Param(aspectRatio, DoubleHelper.get),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  Widget? buildWidget(BuildContext context) {
    var resolvedAspectRatio = resolveParam(aspectRatio);
    if (resolvedAspectRatio == null) {
      return resolveParam(child);
    }
    return AspectRatio(
      aspectRatio: resolvedAspectRatio,
      child: resolveParam(child),
    );
  }
}
