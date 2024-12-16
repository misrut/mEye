import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSliverAppBar.dart';

class MiSliverAppBarBuilder implements IMiWidgetBuilder {
  static const componentName = 'sliverAppBar';

  const MiSliverAppBarBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    Map widgetArgs,
  ) {
    return MiSliverAppBar(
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
      title: Param.nullable<dynamic, dynamic>(component['title']),
      onTapAction:
          Param.nullable<String, String>(component['profileTapAction']),
      backButtonRoute:
          Param.nullable<String, String>(component['backButtonRoute']),
      trailingButtons: Param.nullable<List, List>(
          factory.resolve(component['trailingButtons'], widgetArgs)),
      tabBarButtons: Param.nullable<List, List>(component['tabBarButtons']),
      pinnedComponent: Param.nullable<Widget, Map>(
          factory.resolve(component['pinnedComponent'], widgetArgs)),
      expandedComponent: Param.nullable<Widget, Map>(
          factory.resolve(component['expandedComponent'], widgetArgs)),
    );
  }
}
