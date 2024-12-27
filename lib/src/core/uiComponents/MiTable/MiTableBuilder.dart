import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiTable.dart';

class MiTableBuilder implements IMiWidgetBuilder {
  static const componentName = 'table';

  const MiTableBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiTable(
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
      data: ParamDeprecated.nullable<List, List>(component['data']),
      columns: ParamDeprecated.nullable<List, List>(component['columns']),
      canSelectRow:
          ParamDeprecated.nullable<bool, bool>(component['canSelectRow']),
      allowMultipleSelectRow: ParamDeprecated.nullable<bool, bool>(
          component['allowMultipleSelectRow']),
      onSelectRow: ParamDeprecated.nullable(component['onSelectRow']),
      selectedRowKey: ParamDeprecated.nullable(component['selectedRowKey']),
    );
  }
}
