import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/TextInputTypeHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDatePicker.dart';

class MiDatePickerBuilder implements IMiWidgetBuilder {
  static const String componentName = 'datePicker';

  const MiDatePickerBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDatePicker(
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
      label: ParamDeprecated.nullable(component['label']),
      labelBehavior: ParamDeprecated.nullable(component['labelBehavior']),
      dateDisplayFormat: ParamDeprecated.nullable(component['dateDisplayFormat']),
      value: ParamDeprecated.nullable(component['value']),
      valueType: ParamDeprecated.nullable(component['valueType']),
      keyboardType:
          ParamDeprecated.nullable(component['keyboardType'], TextInputTypeHelper.get),
      validationRegex: ParamDeprecated.nullable(component['validationRegex']),
      validationMessage: ParamDeprecated.nullable(component['validationMessage']),
      enabled: ParamDeprecated.nullable(component['enabled']),
      fillColor: ParamDeprecated.nullable(
          component['fillColor'], cubit.themeRepository.helper.get),
      isRequired: ParamDeprecated.nullable(component['isRequired']),
      roundBorders: ParamDeprecated.nullable(component['roundBorders']),
      borderRadius: ParamDeprecated.nullable(component['borderRadius']),
      borderColor: ParamDeprecated.nullable(
          component['borderColor'], cubit.themeRepository.helper.get),
      focusBorderColor: ParamDeprecated.nullable(
          component['focusBorderColor'], cubit.themeRepository.helper.get),
      onChangedAction: ParamDeprecated.nullable(component['onChangedAction']),
      controller: TextEditingController(),
    );
  }
}
