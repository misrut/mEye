import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MerchantMessage.dart';

class MerchantMessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'merchantMessage';
  static const componentTypeName = 'merchant';

  const MerchantMessageBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MerchantMessage(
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
      index: component['index'],
      text: Param.nullable<String, String>(component['text']),
      actions: Param.nullable<List, List>(component['actions']),
      sentByClient: Param.nullable<bool, bool>(component['sentByClient']),
      delay: Param.nullable<int, int>(component['delay']),
      data: Param.nullable<dynamic, String>(component['data']),
      initialCount: Param.nullable<int, int>(component['initialCount']),
      incrementCount: Param.nullable<int, int>(component['incrementCount']),
      action: Param.nullable<String, String>(component['action']),
    );
  }
}
