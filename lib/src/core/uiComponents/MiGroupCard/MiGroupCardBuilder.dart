// import 'package:flutter/material.dart';
// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';

// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiGroupCard.dart';

// class MiGroupCardBuilder implements IMiWidgetBuilder {
//   static const componentName = 'groupCard';

//   const MiGroupCardBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiGroupCard(
//       cubit: cubit,
//       widgetArgs: widgetArgs,
//       color: Param.nullable<Color, String>(
//           component['color'], cubit.themeRepository.helper.get),
//       width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
//       padding: Param.nullable<EdgeInsets, List>(
//           component['padding'], EdgeInsetsHelper.get),
//       margin: Param.nullable<EdgeInsets, List>(component['margin']),
//       alignment: Param.nullable<Alignment, String>(
//           component['alignment'], AlignmentHelper.get),
//       height:
//           Param.nullable<double, num>(component['height'], DoubleHelper.get),
//       listKey: Param.nullable<List, String>(component['listKey']),
//       spacing:
//           Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
//       searchable: Param.nullable<bool, bool>(component['searchable']),
//       childComponent: Param.nullable<Map, Map>(
//         component['childComponent'],
//       ),
//       title: Param.nullable<String, String>(component['title']),
//       titleSize:
//           Param.nullable<double, num>(component['titleSize'], DoubleHelper.get),
//       buttons: Param.nullable<List<Widget>, List>(
//           factory.resolve(component['buttons'], cubit, widgetArgs)),
//       emptyDisplayText:
//           Param.nullable<String, String>(component['emptyDisplayText']),
//       layoutConfig: Param.nullable<String, String>(component['layoutConfig']),
//       titleColor: Param.nullable<String, String>(
//         component['titleColor'],
//       ),
//     );
//   }
// }
