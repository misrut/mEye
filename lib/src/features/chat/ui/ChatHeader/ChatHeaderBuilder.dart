import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'ChatHeader.dart';

class ChatHeaderBuilder implements IMiWidgetBuilder {
  static const componentName = 'chatHeader';

  const ChatHeaderBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return ChatHeader(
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
      image: ParamDeprecated.nullable<String, String>(component['image']),
      name: ParamDeprecated.nullable<String, String>(component['name']),
      profileTapAction: ParamDeprecated.nullable<String, String>(
          component['profileTapAction']),
      backButtonRoute: ParamDeprecated.nullable<String, String>(
          component['backButtonRoute']),
      trailingButtons: ParamDeprecated.nullable<List, List>(
          factory.resolve(component['trailingButtons'], cubit, widgetArgs)),
      availabilityStatus:
          ParamDeprecated.nullable<bool, Map>(component['availabilityStatus']),
    );
  }
}
