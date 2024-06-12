import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/MapPageLayout.dart';

class MapPageLayoutBuilder implements IMiWidgetBuilder {
  static const componentName = 'mapPageLayout';
  static const typeValue = 'mapPage';

  const MapPageLayoutBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MapPageLayout(
        cubit: factory.cubit,
        widgetArgs: widgetArgs,
        color: Param.nullable<Color, String>(
          component['color'],
          factory.cubit.themeRepository.helper.get,
        ),
        width: Param.nullable<double, num>(
          component['width'],
          DoubleHelper.get,
        ),
        padding: Param.nullable<EdgeInsets, List>(
          component['padding'],
          EdgeInsetsHelper.get,
        ),
        margin: Param.nullable<EdgeInsets, List>(
          component['margin'],
          EdgeInsetsHelper.get,
        ),
        alignment: Param.nullable<Alignment, String>(
          component['alignment'],
          AlignmentHelper.get,
        ),
        height: Param.nullable<double, num>(
          component['height'],
          DoubleHelper.get,
        ),
        bgColor: Param.nullable<Color, String>(
          component['bgColor'],
          factory.cubit.themeRepository.helper.get,
        ),
        bottomSheet: Param.nullable<Widget, Map<String, dynamic>>(
          factory.resolve(
            component['bottomSheet'],
            widgetArgs,
          ),
        ),
        sideSheet: Param.nullable<Widget, Map<String, dynamic>>(
          factory.resolve(
            component['sideSheet'],
            widgetArgs,
          ),
        ),
        orderData: Param.nullable<Map<String, dynamic>, Map<String, dynamic>>(
          component['orderData'],
        ),
        headerLeadingButton: Param.nullable<Widget, Map<String, dynamic>>(
          factory.resolve(
            component['headerLeadingButton'],
            widgetArgs,
          ),
        ),
        onMapCreated: Param.nullable<List, List>(
          factory.resolve(
            component['onMapCreated'],
            widgetArgs,
          ),
        ));
  }
}
