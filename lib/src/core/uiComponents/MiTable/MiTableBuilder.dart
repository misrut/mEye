import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiTable.dart';

class MiTableBuilder implements IMiWidgetBuilder {
  static const componentName = 'table';

  const MiTableBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiTable(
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
      data: Param.nullable<List, List>(component['data']),
      columns: Param.nullable<List, List>(component['columns']),
      canSelectRow: Param.nullable<bool, bool>(component['canSelectRow']),
      allowMultipleSelectRow:
          Param.nullable<bool, bool>(component['allowMultipleSelectRow']),
      onSelectRow: Param.nullable(component['onSelectRow']),
      selectedRowKey: Param.nullable(component['selectedRowKey']),
    );
  }
}
