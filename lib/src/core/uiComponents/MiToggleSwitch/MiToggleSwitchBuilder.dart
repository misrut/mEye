import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiToggleSwitch.dart';

class MiToggleSwitchBuilder implements IMiWidgetBuilder {
  static const componentName = 'toggleButton';

  const MiToggleSwitchBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiToggleSwitch(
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
      value: Param.nullable<dynamic, String>(component['value']),
      defaultBoolState:
          Param.nullable<bool, bool>(component['defaultBoolState']),
      trueValue: Param.nullable<dynamic, String>(component['trueValue']),
      falseValue: Param.nullable<dynamic, String>(component['falseValue']),
      label: Param.nullable<String, String>(component['label']),
      tile: Param.nullable<bool, bool>(component['tile']),
      activeColor: Param.nullable<Color, String>(
          component['activeColor'], factory.cubit.themeRepository.helper.get),
      inactiveColor: Param.nullable<Color, String>(
          component['inactiveColor'], factory.cubit.themeRepository.helper.get),
      action: Param.nullable<dynamic, String>(component['actionName']),
    );
  }
}
