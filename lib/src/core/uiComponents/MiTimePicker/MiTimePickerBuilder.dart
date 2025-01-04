import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiTimePicker.dart';

class MiTimePickerBuilder implements IMiWidgetBuilder {
  static const String componentName = 'timePicker';

  const MiTimePickerBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiTimePicker(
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
      label: Param.nullable(component['label']),
      labelBehavior: Param.nullable(component['labelBehavior']),
      value: Param.nullable(component['value']),
      format: Param.nullable(component['format']),
      validationRegex: Param.nullable(component['validationRegex']),
      validationMessage: Param.nullable(component['validationMessage']),
      enabled: Param.nullable(component['enabled']),
      fillColor: Param.nullable(
          component['fillColor'], cubit.themeRepository.helper.get),
      isRequired: Param.nullable(component['isRequired']),
      roundBorders: Param.nullable(component['roundBorders']),
      borderRadius: Param.nullable(component['borderRadius']),
      borderColor: Param.nullable(
          component['borderColor'], cubit.themeRepository.helper.get),
      focusBorderColor: Param.nullable(
          component['focusBorderColor'], cubit.themeRepository.helper.get),
      onChangedAction: Param.nullable(component['onChangedAction']),
      controller: TextEditingController(),
    );
  }
}
