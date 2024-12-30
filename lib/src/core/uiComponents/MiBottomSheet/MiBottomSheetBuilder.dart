import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiBottomSheet/MiBottomSheet.dart';

class MiBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'bottomSheet';

  const MiBottomSheetBuilder();

  @override
  Widget? build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiButtomSheet(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
        component['color'],
        cubit.themeRepository.helper.get,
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
      orderData: Param.nullable<Map, Map>(
        component['orderData'],
      ),
    );
  }
}
