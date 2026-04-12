// import 'package:flutter/material.dart';

// import 'package:meye/src/core/helpers/AlignmentHelper.dart';
// import 'package:meye/src/core/helpers/DoubleHelper.dart';
// import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:meye/src/core/models/ParamDeprecated.dart';
// import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiSection.dart';

// class MiSectionBuilder implements IMiWidgetBuilder {
//   static const componentName = 'section';

//   const MiSectionBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiSection(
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
//       sectionConfig: Param.nullable<Map, Map>(component),
//     );
//   }
// }
