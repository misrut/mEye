import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiHeader.dart';

class MiHeaderBuilder implements IMiWidgetBuilder {
  static const componentName = 'header';

  const MiHeaderBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiHeader(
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
      title: Param.nullable<String, String>(component['title']),
      leading: Param.nullable<Widget, Map>(
          factory.resolve(component['leading'], cubit, widgetArgs)),
      actions: Param.nullable<List, List>(
          factory.resolve(component['actions'], cubit, widgetArgs)),
      searchBar: Param.nullable<Widget, Map>(
          factory.resolve(component['searchBar'], cubit, widgetArgs)),
    );
  }
}
