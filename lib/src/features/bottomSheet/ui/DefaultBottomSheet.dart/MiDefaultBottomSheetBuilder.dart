import 'package:flutter/material.dart';

import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDefaultBottomSheet.dart';

class MiDefaultBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'defaultBottomSheet';
  static const typeValue = 'defaultBottomSheet';

  const MiDefaultBottomSheetBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDefaultBottomSheet(
      form: component['form'] == true,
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
      childComponent: ParamDeprecated.nullable<Map, Map>(component['childComponent']),
    );
  }
}
