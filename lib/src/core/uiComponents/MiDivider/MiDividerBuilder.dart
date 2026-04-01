import 'package:flutter/material.dart';

import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/AxisHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDivider.dart';

class MiDividerBuilder implements IMiWidgetBuilder {
  static const componentName = 'divider';

  const MiDividerBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDivider(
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
      direction:
          ParamDeprecated.nullable<Axis, String>(component['direction'], AxisHelper.get),
      thickness:
          ParamDeprecated.nullable<double, num>(component['thickness'], DoubleHelper.get),
      dotted: ParamDeprecated.nullable<bool, bool>(component['dotted']),
      dashLength: ParamDeprecated.nullable<double, num>(
          component['dashLength'], DoubleHelper.get),
      dashGapLength: ParamDeprecated.nullable<double, num>(
          component['dashGapLength'], DoubleHelper.get),
    );
  }
}
