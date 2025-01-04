// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
// import 'package:misrut_core/src/features/chat/ui/ChatPageLayout/ChatPageLayout.dart';

// class ChatPageLayoutBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'chatPageLayout';
//   static const String typeValue = 'chat';

//   const ChatPageLayoutBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return ChatPageLayout(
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
//       bgColor: ParamDeprecated.nullable<Color, String>(
//           component['bgColor'], cubit.themeRepository.helper.get, 'white'),
//       header: ParamDeprecated.nullable<Widget, Map>(
//           factory.resolve(component['header'], cubit, widgetArgs)),
//       progressBarConfig:
//           ParamDeprecated.nullable<Map, Map>(component['progressBarConfig']),
//     );
//   }
// }
