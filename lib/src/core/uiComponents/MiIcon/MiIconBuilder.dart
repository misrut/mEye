// import 'package:flutter/material.dart';

// import 'package:meye/src/core/helpers/AlignmentHelper.dart';
// import 'package:meye/src/core/helpers/DoubleHelper.dart';
// import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:meye/src/core/helpers/IconDataHelper.dart';
// import 'package:meye/src/core/models/ParamDeprecated.dart';
// import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiIcon.dart';

// class MiIconBuilder implements IMiWidgetBuilder {
//   static const componentName = 'icon';

//   const MiIconBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiIcon(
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
//       icon: ParamDeprecated.nullable<IconData, String>(
//           component['icon'], IconDataHelper.get),
//       size: ParamDeprecated.nullable<double, num>(
//           component['size'], DoubleHelper.get),
//     );
//   }
// }
