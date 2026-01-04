import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSelectFromListButton.dart';

class MiSelectFromListButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'selectFromList';

  const MiSelectFromListButtonBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSelectFromListButton(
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
      selectedItems: ParamDeprecated.nullable<List, List>(component['selectedItems']),
      pageTitle: ParamDeprecated.nullable<String, String>(component['pageTitle']),
      pageItemName: ParamDeprecated.nullable<String, String>(component['pageItemName']),
      pageItemsApi: ParamDeprecated.nullable<Map, Map>(component['pageItemsApi']),
      pageItemsId: ParamDeprecated.nullable<String, String>(component['pageItemsId']),
      pageItemsQuantity:
          ParamDeprecated.nullable<String, String>(component['pageItemsQuantity']),
      pageItemSearchProps:
          ParamDeprecated.nullable<List, List>(component['pageItemSearchProps']),
      pageSearchLabel:
          ParamDeprecated.nullable<String, String>(component['pageSearchLabel']),
      pageItemCardLine1:
          ParamDeprecated.nullable<String, String>(component['pageItemCardLine1']),
      pageItemCardLine2:
          ParamDeprecated.nullable<String, String>(component['pageItemCardLine2']),
      pageSaveApi: ParamDeprecated.nullable<Map, Map>(component['pageSaveApi']),
      button: ParamDeprecated.nullable<Widget, Map>(
          factory.resolve(component['button'], cubit, widgetArgs)),
      isRequired: ParamDeprecated.nullable<bool, bool>(component['isRequired']),
      pagePopAction: ParamDeprecated.nullable<Map, Map>(component['pagePopAction']),
      itemList: ParamDeprecated.nullable<List, List>(component['itemList']),
    );
  }
}
