import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiGroupCardList.dart';

class MiGroupCardListBuilder implements IMiWidgetBuilder {
  static const componentName = 'groupCardList';

  const MiGroupCardListBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiGroupCardList(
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
      innerListKey: Param.nullable<List, String>(component['innerListKey']),
      searchable: Param.nullable<bool, bool>(component['searchable']),
      spacing:
          Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
      innerSpacing: Param.nullable<double, num>(
          component['innerSpacing'], DoubleHelper.get),
      title: Param.nullable<String, String>(component['title']),
      titleSize:
          Param.nullable<double, num>(component['titleSize'], DoubleHelper.get),
      buttons: Param.nullable<List<Widget>, List>(
          factory.resolve(component['buttons'], widgetArgs)),
      miFactory: factory,
      childComponent:
          Param.nullable<Map<String, dynamic>, Map<String, dynamic>>(
        component['childComponent'],
      ),
      titleColor: Param.nullable<String, String>(
          component['titleColor'],),
    );
  }
}
