// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
// import 'package:misrut_core/src/core/uiComponents/MapPageLayout/MapPageLayout.dart';

// class MapPageLayoutBuilder implements IMiWidgetBuilder {
//   static const componentName = 'mapPageLayout';
//   static const typeValue = 'mapPage';

//   const MapPageLayoutBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MapPageLayout(
//         cubit: cubit,
//         widgetArgs: widgetArgs,
//         color: ParamDeprecated.nullable<Color, String>(
//           component['color'],
//           cubit.themeRepository.helper.get,
//         ),
//         width: ParamDeprecated.nullable<double, num>(
//           component['width'],
//           DoubleHelper.get,
//         ),
//         padding: ParamDeprecated.nullable<EdgeInsets, List>(
//           component['padding'],
//           EdgeInsetsHelper.get,
//         ),
//         margin: ParamDeprecated.nullable<EdgeInsets, List>(
//           component['margin'],
//           EdgeInsetsHelper.get,
//         ),
//         alignment: ParamDeprecated.nullable<Alignment, String>(
//           component['alignment'],
//           AlignmentHelper.get,
//         ),
//         height: ParamDeprecated.nullable<double, num>(
//           component['height'],
//           DoubleHelper.get,
//         ),
//         bgColor: ParamDeprecated.nullable<Color, String>(
//           component['bgColor'],
//           cubit.themeRepository.helper.get,
//         ),
//         bottomSheet: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(
//             component['bottomSheet'],
//             cubit,
//             widgetArgs,
//           ),
//         ),
//         sideSheet: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(
//             component['sideSheet'],
//             cubit,
//             widgetArgs,
//           ),
//         ),
//         orderData: ParamDeprecated.nullable<Map, Map>(
//           component['orderData'],
//         ),
//         headerLeadingButton: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(
//             component['headerLeadingButton'],
//             cubit,
//             widgetArgs,
//           ),
//         ),
//         onMapCreated: ParamDeprecated.nullable<List, List>(
//           factory.resolve(
//             component['onMapCreated'],
//             cubit,
//             widgetArgs,
//           ),
//         ));
//   }
// }
