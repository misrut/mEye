import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'ProductMessage.dart';

class ProductMessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'productMessage';
  static const componentTypeName = 'product';

  const ProductMessageBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return ProductMessage(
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
      index: component['index'],
      text: ParamDeprecated.nullable<String, String>(component['text']),
      profilePhoto: ParamDeprecated.nullable<String, String>(component['profilePhoto']),
      actions: ParamDeprecated.nullable<List, List>(component['actions']),
      sentByClient: ParamDeprecated.nullable<bool, bool>(component['sentByClient']),
      delay: ParamDeprecated.nullable<int, int>(component['delay']),
      data: ParamDeprecated.nullable<dynamic, String>(component['data']),
      action: ParamDeprecated.nullable<String, String>(component['action']),
      showMerchDetails:
          ParamDeprecated.nullable<bool, bool>(component['showMerchDetails']),
      showCartButton:
          ParamDeprecated.nullable<bool, bool>(component['showCartButton']),
    );
  }
}
