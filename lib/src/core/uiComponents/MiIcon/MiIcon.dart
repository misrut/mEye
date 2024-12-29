import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiIcon extends MiStatelessWidget {
  final Param<IconData, String> icon =
      const Param('icon', helper: IconDataHelper.get);
  final Param<double, num> size = const Param('size', helper: DoubleHelper.get);

  static const String componentName = 'icon';
  @override
  String get getComponentName => componentName;

  const MiIcon({
    super.key,
    required super.componentConfig,
  });

  const MiIcon.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // MiIcon.internal({
  //   super.key,
  //   super.cubit,
  //   super.widgetArgs,
  //   String? color,
  //   num? width,
  //   num? height,
  //   List? padding,
  //   List? margin,
  //   String? alignment,
  //   String? icon,
  //   num? size,
  // })  : icon = Param(icon, IconDataHelper.get),
  //       size = Param(size, DoubleHelper.get),
  //       super(
  //         color: Param(color, cubit?.themeRepository.helper.get),
  //         width: Param(width, DoubleHelper.get),
  //         height: Param(height, DoubleHelper.get),
  //         padding: Param(padding, EdgeInsetsHelper.get),
  //         margin: Param(margin, EdgeInsetsHelper.get),
  //         alignment: Param(alignment, AlignmentHelper.get),
  //       );

  @override
  Widget buildWidget(BuildContext context) {
    return Icon(
      resolveParam(icon),
      size: resolveParam(size),
      color: resolveParam(color),
    );
  }
}
