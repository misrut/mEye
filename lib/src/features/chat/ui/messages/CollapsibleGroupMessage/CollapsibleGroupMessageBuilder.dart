import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'CollapsibleGroupMessage.dart';

class CollapsibleGroupMessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'collapsibleGroupMessage';
  static const componentTypeName = 'collapsibleGroup';

  const CollapsibleGroupMessageBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return CollapsibleGroupMessage(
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
      groupCard: ParamDeprecated.nullable<Map, Map>(component['groupCard']),
      childCard: ParamDeprecated.nullable<Map, Map>(component['childCard']),
      innerChildListKey:
          ParamDeprecated.nullable<dynamic, String>(component['innerChildListKey']),
      startAsCollapsed:
          ParamDeprecated.nullable<bool, bool>(component['startAsCollapsed']),
    );
  }
}
