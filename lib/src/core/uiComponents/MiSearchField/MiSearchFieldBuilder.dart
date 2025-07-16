// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiSearchField.dart';

// class MiSearchFieldBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'searchField';

//   const MiSearchFieldBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiSearchField(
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
//       label: Param.nullable(component['label'], null, "Search"),
//       labelBehavior: Param.nullable(component['labelBehavior']),
//       fontSize: Param.nullable(component['fontSize'], DoubleHelper.get),
//       fillColor: Param.nullable(
//           component['fillColor'], cubit.themeRepository.helper.get),
//       borderColor: Param.nullable(
//           component['borderColor'], cubit.themeRepository.helper.get),
//       focusBorderColor: Param.nullable(
//           component['focusBorderColor'], cubit.themeRepository.helper.get),
//       borderRadius: Param.nullable(component['borderRadius'], DoubleHelper.get),
//       listKey: Param.nullable(component['listKey']),
//       props: Param.nullable(component['props']),
//       nestedListKey: Param.nullable(component['nestedListKey']),
//       nestedProps: Param.nullable(component['nestedProps']),
//     );
//   }
// }
