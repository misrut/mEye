import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart';

class DefaultPageLayoutBuilder implements IMiWidgetBuilder {
  static const String componentName = 'defaultPageLayout';
  static const String typeValue = 'default';

  const DefaultPageLayoutBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    Map widgetArgs,
  ) {
    return DefaultPageLayout(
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
      header: Param.nullable<Widget, Map>(
        factory.resolve(component['header'], widgetArgs),
      ),
      body: Param.nullable<List<Widget>, List>(
        factory.resolve(component['body'], widgetArgs),
      ),
      bodySpacing: Param.nullable<double, num>(
        component['bodySpacing'],
        DoubleHelper.get,
      ),
      footer: Param.nullable<Widget, Map>(
        factory.resolve(component['footer'], widgetArgs),
      ),
      canRefresh: Param.nullable<bool, bool>(
        factory.resolve(component['canRefresh'], widgetArgs),
      ),
      layoutConfig: Param.nullable<String, String>(
        component['layoutConfig'],
      ),
      buttons: Param.nullable<List<Widget>, List>(
        factory.resolve(component['buttons'], widgetArgs),
      ),
      floatingActionButton: Param.nullable(component['floatingActionButton']),
      popRoute: Param.nullable(component['popRoute']),
    );
  }
}
