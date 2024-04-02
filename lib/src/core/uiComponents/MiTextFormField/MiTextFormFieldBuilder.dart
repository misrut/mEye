import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/TextInputTypeHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiTextFormField.dart';

class MiTextFormFieldBuilder implements IMiWidgetBuilder {
  static const String componentName = 'textField';

  const MiTextFormFieldBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiTextFormField(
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
      label: Param.nullable(component['label']),
      labelBehavior: Param.nullable(component['labelBehavior']),
      value: Param.nullable(component['value']),
      valueType: Param.nullable(component['valueType']),
      keyboardType:
          Param.nullable(component['keyboardType'], TextInputTypeHelper.get),
      validationRegex: Param.nullable(component['validationRegex']),
      validationMessage: Param.nullable(component['validationMessage']),
      enabled: Param.nullable(component['enabled']),
      fillColor: Param.nullable(
          component['fillColor'], factory.cubit.themeRepository.helper.get),
      isRequired: Param.nullable(component['isRequired']),
      roundBorders: Param.nullable(component['roundBorders']),
      borderRadius: Param.nullable(component['borderRadius']),
      borderColor: Param.nullable(
          component['borderColor'], factory.cubit.themeRepository.helper.get),
      focusBorderColor: Param.nullable(
          component['focusBorderColor'], factory.cubit.themeRepository.helper.get), 
      onChangedAction: Param.nullable(component['onChangedAction']),
      // controller: TextEditingController(),
    );
  }
}
