import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiRow.dart';

class MiRowBuilder implements IMiWidgetBuilder {
  static const componentName = 'row';

  const MiRowBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiRow(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(
          component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height: ParamDeprecated.nullable<double, num>(
          component['height'], DoubleHelper.get),
      children: ParamDeprecated.nullable(
          factory.resolve(component['children'], cubit, widgetArgs)),
      spacing: ParamDeprecated.nullable<double, num>(
          component['spacing'], DoubleHelper.get),
      mainAxisAlignment:
          ParamDeprecated.nullable(component['mainAxisAlignment']),
      runSpacing: ParamDeprecated.nullable<double, num>(
          component['runSpacing'], DoubleHelper.get),
      crossAxisAlignment:
          ParamDeprecated.nullable(component['crossAxisAlignment']),
      runAxisAlignment: ParamDeprecated.nullable(
          component['runAxisAlignment'], WrapAlignmentHelper.get),
      wrap: ParamDeprecated.nullable(component['wrap']),
      flexibleChildren: ParamDeprecated.nullable(component['flexibleChildren']),
    );
  }
}
