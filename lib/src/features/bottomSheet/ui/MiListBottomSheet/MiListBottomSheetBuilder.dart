import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiListBottomSheet.dart';

class MiListBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'listBottomSheet';
  static const typeValue = 'listBottomSheet';

  const MiListBottomSheetBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiListBottomSheet(
      cubit: factory.cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          component['color'], factory.cubit.themeRepository.helper.get),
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
      miFactory: factory,
      childComponent:
          Param.nullable<Map<String, dynamic>, Map<String, dynamic>>(
        component['childComponent'],
      ),
      emptyDisplayText:
          Param.nullable<String, String>(component['emptyDisplayText']),
      layoutConfig: Param.nullable<String, String>(component['layoutConfig']),
    );
  }
}
