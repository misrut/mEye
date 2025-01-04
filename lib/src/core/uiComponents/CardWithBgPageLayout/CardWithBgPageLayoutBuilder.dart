// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// class CardWithBgPageLayoutBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'cardWithBgPageLayout';
//   static const String typeValue = 'cardWithBg';

//   const CardWithBgPageLayoutBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return CardWithBgPageLayout(
//       cubit: cubit,
//       widgetArgs: widgetArgs,
//       color: ParamDeprecated.nullable<Color, String>(
//         component['color'],
//         cubit.themeRepository.helper.get,
//       ),
//       width: ParamDeprecated.nullable<double, num>(
//         component['width'],
//         DoubleHelper.get,
//       ),
//       padding: ParamDeprecated.nullable<EdgeInsets, List>(
//         component['padding'],
//         EdgeInsetsHelper.get,
//       ),
//       margin: ParamDeprecated.nullable<EdgeInsets, List>(
//         component['margin'],
//         EdgeInsetsHelper.get,
//       ),
//       alignment: ParamDeprecated.nullable<Alignment, String>(
//         component['alignment'],
//         AlignmentHelper.get,
//       ),
//       height: ParamDeprecated.nullable<double, num>(
//         component['height'],
//         DoubleHelper.get,
//       ),
//       bgColor: ParamDeprecated.nullable<Color, String>(
//         component['bgColor'],
//         cubit.themeRepository.helper.get,
//       ),
//       header: ParamDeprecated.nullable<Widget, Map>(
//         factory.resolve(component['header'], cubit, widgetArgs),
//       ),
//       body: ParamDeprecated.nullable<List<Widget>, List>(
//         factory.resolve(component['body'], cubit, widgetArgs),
//       ),
//       bodySpacing: ParamDeprecated.nullable<double, num>(
//         component['bodySpacing'],
//         DoubleHelper.get,
//       ),
//       footer: ParamDeprecated.nullable<Widget, Map>(
//         factory.resolve(component['footer'], cubit, widgetArgs),
//       ),
//       canRefresh: ParamDeprecated.nullable<bool, bool>(
//         factory.resolve(component['canRefresh'], cubit, widgetArgs),
//       ),
//       crossAxisAlignment: ParamDeprecated.nullable<CrossAxisAlignment, String>(
//         component['crossAxisAlignment'],
//         CrossAxisAlignmentHelper.get,
//       ),
//       mainAxisAlignment: ParamDeprecated.nullable<MainAxisAlignment, String>(
//         component['mainAxisAlignment'],
//         MainAxisAlignmentHelper.get,
//       ),
//     );
//   }
// }
