// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiButton.dart';

// /// Params
// ///
// /// type: String -> {filled, outlined, text, elevated, tonal},
// /// These types dictate the color of the label, icon and the button
// ///
// /// label: String or MiText
// /// It is the text part of a button. It can be used with or without icons.
// ///
// /// icon: String, MiIcon
// /// It is the icon part of a button. It can be used with or without a label. Without a label, an IconButton variation is created.
// ///
// /// large: bool
// /// Defines if the button will take the entire horizontal space available

// class MiButtonBuilder extends IMiWidgetBuilder {
//   static const String componentName = 'button';

//   const MiButtonBuilder();

//   @override
//   Widget? build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiButton(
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
//       action: Param.nullable<dynamic, String>(component['actionName']),
//       label: Param(component['label']),
//       icon: Param(component['icon']),
//       type: Param<String, String>(component['type']),
//       borderRadius: Param.nullable<double, num>(
//           component['borderRadius'], DoubleHelper.get),
//       borderColor: Param.nullable<Color, String>(
//           component['borderColor'], cubit.themeRepository.helper.get),
//       large: Param<bool, bool>(component['large']),
//     );
//   }
// }
