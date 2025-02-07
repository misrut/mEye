import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'SmallCardMessage.dart';

class SmallCardMessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'smallCardMessage';
  static const componentTypeName = 'smallCard';

  const SmallCardMessageBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return SmallCardMessage(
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
      index: component['index'],
      text: Param.nullable<String, String>(component['text']),
      profilePhoto: Param.nullable<String, String>(component['profilePhoto']),
      actions: Param.nullable<List, List>(component['actions']),
      sentByClient: Param.nullable<bool, bool>(component['sentByClient']),
      delay: Param.nullable<int, int>(component['delay']),
      data: Param.nullable<dynamic, String>(component['data']),
      line1: Param.nullable<String, String>(component['line1']),
      line2: Param.nullable<String, String>(component['line2']),
      line3: Param.nullable<String, String>(component['line3']),
      action: Param.nullable(component['action']),
    );
  }
}
