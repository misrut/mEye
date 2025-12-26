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
      value: ParamDeprecated.nullable<dynamic, String>(component['value']),
      defaultBoolState:
          ParamDeprecated.nullable<bool, bool>(component['defaultBoolState']),
      trueValue: ParamDeprecated.nullable<dynamic, String>(component['trueValue']),
      falseValue: ParamDeprecated.nullable<dynamic, String>(component['falseValue']),
      label: ParamDeprecated.nullable<String, String>(component['label']),
      tile: ParamDeprecated.nullable<bool, bool>(component['tile']),
      activeColor: ParamDeprecated.nullable<Color, String>(
          component['activeColor'], cubit.themeRepository.helper.get),
      inactiveColor: ParamDeprecated.nullable<Color, String>(
          component['inactiveColor'], cubit.themeRepository.helper.get),
      action: ParamDeprecated.nullable<dynamic, String>(component['actionName']),
      helperText: ParamDeprecated.nullable<String, String>(component['helperText']),
      helperColor: ParamDeprecated.nullable<String, String>(component['helperColor']),
      helperAction: ParamDeprecated.nullable<dynamic, dynamic>(component['helperAction']),
      helperFontSize: ParamDeprecated.nullable<int, int>(component['helperFontSize']),
      showHelper: ParamDeprecated.nullable<bool, bool>(component['showHelper']),
    );
  }
}
