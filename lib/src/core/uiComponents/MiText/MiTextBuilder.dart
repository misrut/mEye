// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/helpers/FontWeight.dart';
// import 'package:misrut_core/src/core/models/Param.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiText.dart';

// class MiText implements IMiWidgetBuilder {
//   static const String componentName = 'text';

//   const MiText();

//   @override
//   Widget? build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiText(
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
//       text: Param.nullable<String, String>(component['text']),
//       size: Param.nullable<double, num>(component['size'], DoubleHelper.get),
//       weight: Param.nullable<FontWeight, int>(
//           component['weight'], FontWeightHelper.get),
//       maxLines: Param.nullable<int, int>(component['maxLines']),
//       collapsible: Param.nullable<bool, bool>(component['collapsible']),
//       fontFamily: Param.nullable<String, String>(component['fontFamily']),
//     );
//   }
// }
