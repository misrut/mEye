import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiProgressForm.dart';

class MiProgressFormBuilder implements IMiWidgetBuilder {
  static const componentName = 'progressForm';

  const MiProgressFormBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiProgressForm(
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
      mainHeading: ParamDeprecated.nullable<Widget, Map>(
          factory.resolve(component['mainHeading'], cubit, widgetArgs)),
      mainTitle:
          ParamDeprecated.nullable<String, String>(component['mainTitle']),
      mainSubTitle:
          ParamDeprecated.nullable<String, String>(component['mainSubTitle']),
      sections: ParamDeprecated.nullable<List, List>(component['sections']),
    );
  }
}
