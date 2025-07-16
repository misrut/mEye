// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiRow.dart';

// class MiRowBuilder implements IMiWidgetBuilder {
//   static const componentName = 'row';

//   const MiRowBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiRow(
//       cubit: cubit,
//       widgetArgs: widgetArgs,
//       color: Param.nullable<Color, String>(
//           component['color'], cubit.themeRepository.helper.get),
//       width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
//       padding: Param.nullable<EdgeInsets, List>(
//           component['padding'], EdgeInsetsHelper.get),
//       margin: Param.nullable<EdgeInsets, List>(
//           component['margin'], EdgeInsetsHelper.get),
//       alignment: Param.nullable<Alignment, String>(
//           component['alignment'], AlignmentHelper.get),
//       height:
//           Param.nullable<double, num>(component['height'], DoubleHelper.get),
//       children: Param.nullable(
//           factory.resolve(component['children'], cubit, widgetArgs)),
//       spacing:
//           Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
//       mainAxisAlignment: Param.nullable(component['mainAxisAlignment']),
//       runSpacing: Param.nullable<double, num>(
//           component['runSpacing'], DoubleHelper.get),
//       crossAxisAlignment: Param.nullable(component['crossAxisAlignment']),
//       runAxisAlignment: Param.nullable(
//           component['runAxisAlignment'], WrapAlignmentHelper.get),
//       wrap: Param.nullable(component['wrap']),
//       flexibleChildren: Param.nullable(component['flexibleChildren']),
//     );
//   }
// }
