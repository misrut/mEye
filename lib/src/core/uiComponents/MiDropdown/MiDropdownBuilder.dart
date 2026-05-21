import 'package:flutter/material.dart';

import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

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
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      value: ParamDeprecated.nullable(component['value']),
      label: ParamDeprecated.nullable(component['label']),
      labelBehavior: ParamDeprecated.nullable(component['labelBehavior']),
      fontSize: ParamDeprecated.nullable(component['fontSize'], DoubleHelper.get),
      fillColor: ParamDeprecated.nullable(
          component['fillColor'], cubit.themeRepository.helper.get),
      borderRadius: ParamDeprecated.nullable(component['borderRadius'], DoubleHelper.get),
      borderColor: ParamDeprecated.nullable(
          component['borderColor'], cubit.themeRepository.helper.get),
      focusBorderColor: ParamDeprecated.nullable(
          component['focusBorderColor'], cubit.themeRepository.helper.get),
      isRequired: ParamDeprecated.nullable(component['isRequired']),
      items: ParamDeprecated.nullable(component['items']),
      apiForItems: ParamDeprecated.nullable(component['apiForItems']),
      itemValueKey: ParamDeprecated.nullable(component['itemValueKey']),
      itemDisplayKey: ParamDeprecated.nullable(component['itemDisplayKey']),
      searchable: ParamDeprecated.nullable(component['searchable']),
      multiSelect: ParamDeprecated.nullable(component['multiSelect']),
      onChangedAction: ParamDeprecated.nullable(component['onChangedAction']),
      uniqueId: ParamDeprecated.nullable(component['uniqueId']),
      helperText: ParamDeprecated.nullable(component['helperText']),
      helperFontSize: ParamDeprecated.nullable(component['helperFontSize'], DoubleHelper.get),
      helperAction: ParamDeprecated.nullable(component['helperAction']),
      helperColor: ParamDeprecated.nullable(component['helperColor']),
      prefixWidget: ParamDeprecated.nullable(component['prefixWidget']),
    );
  }
}
