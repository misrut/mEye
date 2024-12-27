import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSideSheet/MiSideSheet.dart';

class MiSideSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'sideSheet';

  const MiSideSheetBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSideSheet(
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
      titleText:
          ParamDeprecated.nullable<String, String>(component['titleText']),
      highlightLine1:
          ParamDeprecated.nullable<String, String>(component['highlightLine1']),
      highlightLine2:
          ParamDeprecated.nullable<String, String>(component['highlightLine2']),
      sections: ParamDeprecated.nullable<List, List>(component['sections']),
      action: ParamDeprecated.nullable<String, String>(component['action']),
      borderColor: ParamDeprecated.nullable<Color, String>(
          component['borderColor'], cubit.themeRepository.helper.get),
      borderRadius: ParamDeprecated.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      borderWidth: ParamDeprecated.nullable<double, num>(
          component['borderWidth'], DoubleHelper.get),
    );
  }
}
