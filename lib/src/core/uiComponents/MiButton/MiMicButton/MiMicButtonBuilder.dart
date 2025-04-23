import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiMicButton.dart';

class MiMicButtonBuilder extends IMiWidgetBuilder {
  static const String componentName = 'micButton';

  const MiMicButtonBuilder();

  @override
  Widget? build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiMicButton(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      backgroundColor: Param(component['backgroundColor']),
      color: Param<Color, String>(component['buttonColor'], cubit.themeRepository.helper.get),
      action: Param.nullable<dynamic, String>(component['actionName']),
      iconColor: Param<Color, String>(component['iconColor'], cubit.themeRepository.helper.get),
      base64ReturnKey: Param<String, String>(component['base64ReturnKey']),
    );
  }
}
