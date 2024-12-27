import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSliverAppBar.dart';

class MiSliverAppBarBuilder implements IMiWidgetBuilder {
  static const componentName = 'sliverAppBar';

  const MiSliverAppBarBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSliverAppBar(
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
      title: ParamDeprecated.nullable<dynamic, dynamic>(component['title']),
      onTapAction: ParamDeprecated.nullable<String, String>(
          component['profileTapAction']),
      backButtonRoute: ParamDeprecated.nullable<String, String>(
          component['backButtonRoute']),
      trailingButtons: ParamDeprecated.nullable<List, List>(
          factory.resolve(component['trailingButtons'], cubit, widgetArgs)),
      tabBarButtons:
          ParamDeprecated.nullable<List, List>(component['tabBarButtons']),
      pinnedComponent: ParamDeprecated.nullable<Widget, Map>(
          factory.resolve(component['pinnedComponent'], cubit, widgetArgs)),
      expandedComponent: ParamDeprecated.nullable<Widget, Map>(
          factory.resolve(component['expandedComponent'], cubit, widgetArgs)),
    );
  }
}
