// import 'package:flutter/material.dart';

// import 'package:meye/src/core/helpers/AlignmentHelper.dart';
// import 'package:meye/src/core/helpers/DoubleHelper.dart';
// import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:meye/src/core/models/ParamDeprecated.dart';
// import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
// import 'package:meye/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart';

// class DefaultPageLayoutBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'defaultPageLayout';
//   static const String typeValue = 'default';

//   const DefaultPageLayoutBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return DefaultPageLayout(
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
//       layoutConfig: ParamDeprecated.nullable<String, String>(
//         component['layoutConfig'],
//       ),
//       buttons: ParamDeprecated.nullable<List<Widget>, List>(
//         factory.resolve(component['buttons'], cubit, widgetArgs),
//       ),
//       floatingActionButton:
//           ParamDeprecated.nullable(component['floatingActionButton']),
//     );
//   }
// }
