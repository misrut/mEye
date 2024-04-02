import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class CardWithBgPageLayoutBuilder implements IMiWidgetBuilder {
  static const String componentName = 'cardWithBgPageLayout';
  static const String typeValue = 'cardWithBg';

  const CardWithBgPageLayoutBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return CardWithBgPageLayout(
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
      header: Param.nullable<Widget, Map<String, dynamic>>(
        factory.resolve(component['header'], widgetArgs),
      ),
      body: Param.nullable<List<Widget>, List>(
        factory.resolve(component['body'], widgetArgs),
      ),
      bodySpacing: Param.nullable<double, num>(
        component['bodySpacing'],
        DoubleHelper.get,
      ),
      footer: Param.nullable<Widget, Map<String, dynamic>>(
        factory.resolve(component['footer'], widgetArgs),
      ),
      canRefresh: Param.nullable<bool, bool>(
        factory.resolve(component['canRefresh'], widgetArgs),
      ),
      crossAxisAlignment: Param.nullable<CrossAxisAlignment, String>(
        component['crossAxisAlignment'],
        CrossAxisAlignmentHelper.get,
      ),
      mainAxisAlignment: Param.nullable<MainAxisAlignment, String>(
        component['mainAxisAlignment'],
        MainAxisAlignmentHelper.get,
      )
    );
  }
}
