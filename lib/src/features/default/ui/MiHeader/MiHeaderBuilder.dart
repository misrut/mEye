// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiHeader.dart';

// class MiHeaderBuilder implements IMiWidgetBuilder {
//   static const componentName = 'header';

//   const MiHeaderBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiHeader(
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
//       title: ParamDeprecated.nullable<String, String>(component['title']),
//       leading: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(component['leading'], cubit, widgetArgs)),
//       actions: ParamDeprecated.nullable<List, List>(
//           factory.resolve(component['actions'], cubit, widgetArgs)),
//       searchBar: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(component['searchBar'], cubit, widgetArgs)),
//     );
//   }
// }
