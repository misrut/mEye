import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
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
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiProgressBar(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      filledPercent: Param.nullable<double, num>(
          component['filledPercent'], DoubleHelper.get),
      label: Param.nullable<String, String>(component['label']),
      lineHeight: Param.nullable<double, num>(
          component['lineHeight'], DoubleHelper.get),
      progressColor: Param.nullable<Color, String>(
          component['progressColor'], cubit.themeRepository.helper.get),
      backgroundColor: Param.nullable<Color, String>(
          component['backgroundColor'], cubit.themeRepository.helper.get),
      trailingValue: Param.nullable<double, num>(
          component['trailingValue'], DoubleHelper.get),
      leadingValue: Param.nullable<double, num>(
          component['leadingValue'], DoubleHelper.get),
      center: Param.nullable<String, String>(component['center']),
      animation: Param.nullable<bool, bool>(component['animation']),
    );
  }
}
