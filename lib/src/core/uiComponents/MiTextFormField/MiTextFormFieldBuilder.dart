// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/helpers/TextInputTypeHelper.dart';
// import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

// import 'MiTextFormField.dart';

// class MiTextFormFieldBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'textField';

//   const MiTextFormFieldBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     return MiTextFormField(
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
//       label: Param.nullable(component['label']),
//       labelBehavior: Param.nullable(component['labelBehavior']),
//       value: Param.nullable(component['value']),
//       valueType: Param.nullable(component['valueType']),
//       keyboardType:
//           Param.nullable(component['keyboardType'], TextInputTypeHelper.get),
//       validationRegex: Param.nullable(component['validationRegex']),
//       validationMessage: Param.nullable(component['validationMessage']),
//       enabled: Param.nullable(component['enabled']),
//       fillColor: Param.nullable(
//           component['fillColor'], cubit.themeRepository.helper.get),
//       isRequired: Param.nullable(component['isRequired']),
//       roundBorders: Param.nullable(component['roundBorders']),
//       borderRadius: Param.nullable(component['borderRadius']),
//       borderColor: Param.nullable(
//           component['borderColor'], cubit.themeRepository.helper.get),
//       focusBorderColor: Param.nullable(
//           component['focusBorderColor'], cubit.themeRepository.helper.get),
//       onChangedAction: Param.nullable(component['onChangedAction']),
//       maxLines: Param.nullable(component['maxLines']),
//       maxLength: Param.nullable(component['maxLength']),
//       // controller: TextEditingController(),
//     );
//   }
// }
