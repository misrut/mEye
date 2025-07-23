import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiToggleSwitch.dart';

class MiToggleSwitchBuilder implements IMiWidgetBuilder {
  static const componentName = 'toggleButton';

  const MiToggleSwitchBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiToggleSwitch(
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
      value: Param.nullable<dynamic, String>(component['value']),
      defaultBoolState:
          Param.nullable<bool, bool>(component['defaultBoolState']),
      trueValue: Param.nullable<dynamic, String>(component['trueValue']),
      falseValue: Param.nullable<dynamic, String>(component['falseValue']),
      label: Param.nullable<String, String>(component['label']),
      tile: Param.nullable<bool, bool>(component['tile']),
      activeColor: Param.nullable<Color, String>(
          component['activeColor'], cubit.themeRepository.helper.get),
      inactiveColor: Param.nullable<Color, String>(
          component['inactiveColor'], cubit.themeRepository.helper.get),
      action: Param.nullable<dynamic, String>(component['actionName']),
      helperText: Param.nullable<String, String>(component['helperText']),
      helperColor: Param.nullable<String, String>(component['helperColor']),
      helperAction: Param.nullable<dynamic, dynamic>(component['helperAction']),
      helperFontSize: Param.nullable<int, int>(component['helperFontSize']),
      showHelper: Param.nullable<bool, bool>(component['showHelper']),
    );
  }
}
