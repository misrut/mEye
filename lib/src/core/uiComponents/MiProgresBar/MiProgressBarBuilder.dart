import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiProgressBar.dart';

class MiProgressBarBuilder implements IMiWidgetBuilder {
  static const String componentName = 'progressBar';

  const MiProgressBarBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiProgressBar(
      cubit: factory.cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          component['color'], factory.cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      filledPercent:
          Param.nullable<double, num>(component['filledPercent'], DoubleHelper.get),
      label: Param.nullable<String, String>(component['label']),
      lineHeight:  Param.nullable<double, num>(component['lineHeight'], DoubleHelper.get),
      progressColor: Param.nullable<Color, String>(
          component['progressColor'], factory.cubit.themeRepository.helper.get),
      backgroundColor: Param.nullable<Color, String>(
          component['backgroundColor'], factory.cubit.themeRepository.helper.get),
      trailingValue: Param.nullable<String, String>(component['trailingValue']),
      leadingValue: Param.nullable<String, String>(component['leadingValue']),
      trailingLabel: Param.nullable<String, String>(component['trailingLabel']),
      leadingLabel: Param.nullable<String, String>(component['leadingLabel']),
      center: Param.nullable<String, String>(component['center']),
      lineWidth: Param.nullable<double, num>(component['lineWidth'], DoubleHelper.get)

    );
  }
}
