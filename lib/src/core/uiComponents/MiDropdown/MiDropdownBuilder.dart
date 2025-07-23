import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDropdown.dart';

class MiDropdownBuilder implements IMiWidgetBuilder {
  static const String componentName = 'dropdown';

  const MiDropdownBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDropdown(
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
      value: Param.nullable(component['value']),
      label: Param.nullable(component['label']),
      labelBehavior: Param.nullable(component['labelBehavior']),
      fontSize: Param.nullable(component['fontSize'], DoubleHelper.get),
      fillColor: Param.nullable(
          component['fillColor'], cubit.themeRepository.helper.get),
      borderRadius: Param.nullable(component['borderRadius'], DoubleHelper.get),
      borderColor: Param.nullable(
          component['borderColor'], cubit.themeRepository.helper.get),
      focusBorderColor: Param.nullable(
          component['focusBorderColor'], cubit.themeRepository.helper.get),
      isRequired: Param.nullable(component['isRequired']),
      items: Param.nullable(component['items']),
      apiForItems: Param.nullable(component['apiForItems']),
      itemValueKey: Param.nullable(component['itemValueKey']),
      itemDisplayKey: Param.nullable(component['itemDisplayKey']),
      searchable: Param.nullable(component['searchable']),
      multiSelect: Param.nullable(component['multiSelect']),
      onChangedAction: Param.nullable(component['onChangedAction']),
      uniqueId: Param.nullable(component['uniqueId']),
      helperText: Param.nullable(component['helperText']),
      helperFontSize: Param.nullable(component['helperFontSize'], DoubleHelper.get),
      helperAction: Param.nullable(component['helperAction']),
      helperColor: Param.nullable(component['helperColor']),
    );
  }
}
