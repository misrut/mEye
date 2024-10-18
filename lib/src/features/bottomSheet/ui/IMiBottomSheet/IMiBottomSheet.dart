import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

abstract class IMiBottomSheet extends MiStatelessWidget {
  final Param<Map<String, dynamic>, Map<String, dynamic>>? childComponent;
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
    Map<String, dynamic>? childComponent,
  })  : childComponent = Param(childComponent),
        super(
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      color: resolveParam(color) ?? resolveColor('bgColor'),
      height: resolveParam(height) ?? 200,
      child: childComponent?.value,
    );
  }
}
