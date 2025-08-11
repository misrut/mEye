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
      color: Param.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      index: component['index'],
      text: Param.nullable<String, String>(component['text']),
      profilePhoto: Param.nullable<String, String>(component['profilePhoto']),
      actions: Param.nullable<List, List>(component['actions']),
      sentByClient: Param.nullable<bool, bool>(component['sentByClient']),
      delay: Param.nullable<int, int>(component['delay']),
      data: Param.nullable<dynamic, String>(component['data']),
      action: Param.nullable<String, String>(component['action']),
      showMerchDetails:
          Param.nullable<bool, bool>(component['showMerchDetails']),
      showCartButton:
          Param.nullable<bool, bool>(component['showCartButton']),
    );
  }
}
