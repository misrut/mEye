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
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      filledPercent: ParamDeprecated.nullable<double, num>(
          component['filledPercent'], DoubleHelper.get),
      label: ParamDeprecated.nullable<String, String>(component['label']),
      lineHeight: ParamDeprecated.nullable<double, num>(
          component['lineHeight'], DoubleHelper.get),
      progressColor: ParamDeprecated.nullable<Color, String>(
          component['progressColor'], cubit.themeRepository.helper.get),
      backgroundColor: ParamDeprecated.nullable<Color, String>(
          component['backgroundColor'], cubit.themeRepository.helper.get),
      trailingValue: ParamDeprecated.nullable<double, num>(
          component['trailingValue'], DoubleHelper.get),
      leadingValue: ParamDeprecated.nullable<double, num>(
          component['leadingValue'], DoubleHelper.get),
      center: ParamDeprecated.nullable<String, String>(component['center']),
      animation: ParamDeprecated.nullable<bool, bool>(component['animation']),
    );
  }
}
