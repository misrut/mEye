import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'ProductMessageCard.dart';

class ProductMessageCardBuilder implements IMiWidgetBuilder {
  static const componentName = 'productMessageCard';
  static const componentTypeName = 'product';

  const ProductMessageCardBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return ProductMessageCard(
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
      data: ParamDeprecated.nullable<dynamic, String>(component['data']),
      action: ParamDeprecated.nullable<String, String>(component['action']),
      active: component['active'],
      showMerchDetails:
          ParamDeprecated.nullable<bool, bool>(component['showMerchDetails']),
      showCartButton:
          ParamDeprecated.nullable<bool, bool>(component['showCartButton']),
    );
  }
}
