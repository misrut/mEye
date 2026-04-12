import 'package:flutter/material.dart';

import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiListBottomSheet.dart';

class MiListBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'listBottomSheet';
  static const typeValue = 'listBottomSheet';

  const MiListBottomSheetBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiListBottomSheet(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(component['margin']),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      listKey: ParamDeprecated.nullable<List, String>(component['listKey']),
      searchable: ParamDeprecated.nullable<bool, bool>(component['searchable']),
      spacing:
          ParamDeprecated.nullable<double, num>(component['spacing'], DoubleHelper.get),
      childComponent: ParamDeprecated.nullable<Map, Map>(
        component['childComponent'],
      ),
      emptyDisplayText:
          ParamDeprecated.nullable<String, String>(component['emptyDisplayText']),
      layoutConfig: ParamDeprecated.nullable<String, String>(component['layoutConfig']),
    );
  }
}
