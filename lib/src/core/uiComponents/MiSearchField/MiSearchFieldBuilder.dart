import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSearchField.dart';

class MiSearchFieldBuilder implements IMiWidgetBuilder {
  static const String componentName = 'searchField';

  const MiSearchFieldBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSearchField(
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
      label: ParamDeprecated.nullable(component['label'], null, "Search"),
      labelBehavior: ParamDeprecated.nullable(component['labelBehavior']),
      fontSize:
          ParamDeprecated.nullable(component['fontSize'], DoubleHelper.get),
      fillColor: ParamDeprecated.nullable(
          component['fillColor'], cubit.themeRepository.helper.get),
      borderColor: ParamDeprecated.nullable(
          component['borderColor'], cubit.themeRepository.helper.get),
      focusBorderColor: ParamDeprecated.nullable(
          component['focusBorderColor'], cubit.themeRepository.helper.get),
      borderRadius:
          ParamDeprecated.nullable(component['borderRadius'], DoubleHelper.get),
      listKey: ParamDeprecated.nullable(component['listKey']),
      props: ParamDeprecated.nullable(component['props']),
      nestedListKey: ParamDeprecated.nullable(component['nestedListKey']),
      nestedProps: ParamDeprecated.nullable(component['nestedProps']),
    );
  }
}
