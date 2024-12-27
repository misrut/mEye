import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiQuantityButton.dart';

class MiQuantityButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'quantityButton';

  const MiQuantityButtonBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiQuantityButton(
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
      quantityKey:
          ParamDeprecated.nullable<String, String>(component['quantityKey']),
      onIncrement:
          ParamDeprecated.nullable<String, String>(component['onIncrement']),
      onDecrement:
          ParamDeprecated.nullable<String, String>(component['onDecrement']),
    );
  }
}
