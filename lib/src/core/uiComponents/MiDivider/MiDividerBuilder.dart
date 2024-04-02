import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/AxisHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDivider.dart';

class MiDividerBuilder implements IMiWidgetBuilder {
  static const componentName = 'divider';

  const MiDividerBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiDivider(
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
      direction:
          Param.nullable<Axis, String>(component['direction'], AxisHelper.get),
      thickness:
          Param.nullable<double, num>(component['thickness'], DoubleHelper.get),
      dotted: Param.nullable<bool, bool>(component['dotted']),
      dashLength: Param.nullable<double, num>(
          component['dashLength'], DoubleHelper.get),
      dashGapLength: Param.nullable<double, num>(
          component['dashGapLength'], DoubleHelper.get),
    );
  }
}
