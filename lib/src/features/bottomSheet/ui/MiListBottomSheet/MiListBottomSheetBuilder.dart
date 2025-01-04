import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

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
      color: Param.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(component['margin']),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      listKey: Param.nullable<List, String>(component['listKey']),
      searchable: Param.nullable<bool, bool>(component['searchable']),
      spacing:
          Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
      childComponent: Param.nullable<Map, Map>(
        component['childComponent'],
      ),
      emptyDisplayText:
          Param.nullable<String, String>(component['emptyDisplayText']),
      layoutConfig: Param.nullable<String, String>(component['layoutConfig']),
    );
  }
}
