import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiCollapsibleCard.dart';

class MiCollapsibleCardBuilder implements IMiWidgetBuilder {
  static const componentName = 'collapsibleCard';

  const MiCollapsibleCardBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiCollapsibleCard(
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
      cornerLabel: Param.nullable<String, String>(component['cornerLabel']),
      highlightLine1:
          Param.nullable<String, String>(component['highlightLine1']),
      highlightLine2:
          Param.nullable<String, String>(component['highlightLine2']),
      sections: Param.nullable<List, List>(component['sections']),
      action: Param.nullable<String, String>(component['action']),
      borderColor: Param.nullable<Color, String>(
          component['borderColor'], cubit.themeRepository.helper.get),
      borderRadius: Param.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      borderWidth: Param.nullable<double, num>(
          component['borderWidth'], DoubleHelper.get),
      print: Param.nullable<bool, bool>(component['print']),
      printAction: Param.nullable(component['printAction']),
      uniqueId: Param.nullable(component['uniqueId']),
      headerSection: Param.nullable<List, List>(component['headerSection']),
      cardHeaderColor: Param.nullable<Color, String>(
          component['cardHeaderColor'], cubit.themeRepository.helper.get),
    );
  }
}
