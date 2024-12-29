// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiButtonMenu.dart';

// class MiButtonMenuBuilder implements IMiWidgetBuilder {
//   static const componentName = 'buttonMenu';

//   const MiButtonMenuBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiButtonMenu(
//       cubit: cubit,
//       widgetArgs: widgetArgs,
//       color: ParamDeprecated.nullable<Color, String>(
//           component['color'], cubit.themeRepository.helper.get),
//       width: ParamDeprecated.nullable<double, num>(
//           component['width'], DoubleHelper.get),
//       padding: ParamDeprecated.nullable<EdgeInsets, List>(
//           component['padding'], EdgeInsetsHelper.get),
//       margin: ParamDeprecated.nullable<EdgeInsets, List>(
//           component['margin'], EdgeInsetsHelper.get),
//       alignment: ParamDeprecated.nullable<Alignment, String>(
//           component['alignment'], AlignmentHelper.get),
//       height: ParamDeprecated.nullable<double, num>(
//           component['height'], DoubleHelper.get),
//       buttonTiles:
//           ParamDeprecated.nullable<List, List>(component["buttonTiles"]),
//       icon: ParamDeprecated.nullable<IconData, String>(
//           component['icon'], IconDataHelper.get),
//       iconSize: ParamDeprecated.nullable<double, num>(
//           component['iconSize'], DoubleHelper.get),
//       iconColor: ParamDeprecated.nullable<Color, String>(
//           component['iconColor'], cubit.themeRepository.helper.get),
//     );
//   }
// }
