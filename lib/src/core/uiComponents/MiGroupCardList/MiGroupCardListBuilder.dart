// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiGroupCardList.dart';

// class MiGroupCardListBuilder implements IMiWidgetBuilder {
//   static const componentName = 'groupCardList';

//   const MiGroupCardListBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiGroupCardList(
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
//       innerListKey: Param.nullable<List, String>(component['innerListKey']),
//       searchable: Param.nullable<bool, bool>(component['searchable']),
//       spacing:
//           Param.nullable<double, num>(component['spacing'], DoubleHelper.get),
//       innerSpacing: Param.nullable<double, num>(
//           component['innerSpacing'], DoubleHelper.get),
//       title: Param.nullable<String, String>(component['title']),
//       titleSize:
//           Param.nullable<double, num>(component['titleSize'], DoubleHelper.get),
//       buttons: Param.nullable<List<Widget>, List>(
//           factory.resolve(component['buttons'], cubit, widgetArgs)),
//       childComponent: Param.nullable<Map, Map>(
//         component['childComponent'],
//       ),
//       titleColor: Param.nullable<String, String>(
//         component['titleColor'],
//       ),
//     );
//   }
// }
