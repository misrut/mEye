import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSelectFromListBottomSheet.dart';

class MiSelectFromListBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'selectFromListBottomSheet';
  static const typeValue = 'selectFromListBottomSheet';

  const MiSelectFromListBottomSheetBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiSelectFromListBottomSheet(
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
      selectedItems: Param.nullable<List, List>(component['selectedItems']),
      pageTitle: Param.nullable<String, String>(component['pageTitle']),
      pageItemName: Param.nullable<String, String>(component['pageItemName']),
      pageItemsApi: Param.nullable<Map, Map>(component['pageItemsApi']),
      pageItemsId: Param.nullable<String, String>(component['pageItemsId']),
      pageItemsQuantity:
          Param.nullable<String, String>(component['pageItemsQuantity']),
      pageItemSearchProps:
          Param.nullable<List, List>(component['pageItemSearchProps']),
      pageSearchLabel:
          Param.nullable<String, String>(component['pageSearchLabel']),
      pageItemCardLine1:
          Param.nullable<String, String>(component['pageItemCardLine1']),
      pageItemCardLine2:
          Param.nullable<String, String>(component['pageItemCardLine2']),
      pageSaveApi: Param.nullable<Map, Map>(component['pageSaveApi']),
      button: Param.nullable<Widget, Map>(
          factory.resolve(component['button'], widgetArgs)),
      isRequired: Param.nullable<bool, bool>(component['isRequired']),
      pagePopAction: Param.nullable<Map, Map>(component['pagePopAction']),
      childComponent:
          Param.nullable<Map<String, dynamic>, Map<String, dynamic>>(
        component['childComponent'],
      ),
    );
  }
}
