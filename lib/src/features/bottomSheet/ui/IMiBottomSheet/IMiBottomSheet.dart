import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

abstract class IMiBottomSheet extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Map, Map>? childComponent;

  const IMiBottomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required this.childComponent,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
  });

  IMiBottomSheet.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? childComponent,
  })  : childComponent = ParamDeprecated(childComponent),
        super(
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      color: resolveParam(color) ?? resolveColor('bgColor'),
      child: childComponent?.value,
    );
  }
}
