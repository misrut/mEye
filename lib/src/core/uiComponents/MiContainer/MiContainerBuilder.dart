// import 'package:flutter/material.dart';

// import 'package:meye/src/core/helpers/AlignmentHelper.dart';
// import 'package:meye/src/core/helpers/DoubleHelper.dart';
// import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:meye/src/core/models/ParamDeprecated.dart';
// import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiContainer.dart';

// class MiContainerBuilder implements IMiWidgetBuilder {
//   static const componentName = 'container';

//   const MiContainerBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiContainer(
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
//       child: Param.nullable(
//           factory.resolve(component['child'], cubit, widgetArgs)),
//       borderRadius: Param.nullable<double, num>(
//           component['borderRadius'], DoubleHelper.get),
//     );
//   }
// }
