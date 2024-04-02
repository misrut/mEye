// import 'package:flutter/material.dart';
// import 'package:misrut_core/src/core/MiFactory.dart';
// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
// import 'package:misrut_core/src/core/models/Param.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiRow.dart';

// class MiColumnBuilder implements IMiWidgetBuilder {
//   static const componentName = 'row';

//   const MiColumnBuilder();

//   @override
//   Widget build(
//     Map<String, dynamic> component,
//     MiFactory factory,
//     Map<String, dynamic> widgetArgs,
//   ) {
//     return MiRowWithoutWrap(
//       cubit: factory.cubit,
//       widgetArgs: widgetArgs,
//       color: Param.nullable<Color, String>(
//           component['color'], factory.cubit.themeRepository.helper.get),
//       width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
//       padding: Param.nullable<EdgeInsets, List>(
//           component['padding'], EdgeInsetsHelper.get),
//       margin: Param.nullable<EdgeInsets, List>(
//           component['margin'], EdgeInsetsHelper.get),
//       alignment: Param.nullable<Alignment, String>(
//           component['alignment'], AlignmentHelper.get),
//       height:
//           Param.nullable<double, num>(component['height'], DoubleHelper.get),
//       children:
//           Param.nullable(factory.resolve(component['children'], widgetArgs)),
//       spacing:
//           Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
//       mainAxisAlignment: Param.nullable(
//           component['mainAxisAlignment'], MainAxisAlignmentHelper.get),
//       crossAxisAlignment: Param.nullable(
//           component['crossAxisAlignment'], CrossAxisAlignmentHelper.get),
//     );
//   }
// }
