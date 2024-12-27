import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class MiSearchField extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>?
      labelBehavior; // hide, separate, inline
  final ParamDeprecated<double, num>? fontSize;
  // final Param<String, String>? value;
  // final Param<TextInputType, String>? valueType;
  final ParamDeprecated<Color, String>? fillColor;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<Color, String>? borderColor;
  final ParamDeprecated<Color, String>? focusBorderColor;
  // final Param<bool, bool>? isRequired;
  // final Param<String, String>? validationRegex;
  // final Param<String, String>? validationMessage;
  // final String? Function(String?)? validator;
  // final void Function(String?)? onChanged;
  // final TextEditingController? controller;
  // final FocusNode? focusNode;
  final ParamDeprecated<String, String>? listKey;
  final ParamDeprecated<List, List>? props;
  final ParamDeprecated<String, String>? nestedListKey;
  final ParamDeprecated<List, List>? nestedProps;

  const MiSearchField({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.label,
    required this.labelBehavior,
    required this.fontSize,
    required this.fillColor,
    required this.borderRadius,
    required this.borderColor,
    required this.focusBorderColor,
    required this.listKey,
    required this.props,
    required this.nestedListKey,
    required this.nestedProps,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return MiTextFormField(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: padding,
      margin: margin,
      alignment: alignment,
      color: color,
      width: width,
      height: height,
      label: label,
      labelBehavior: labelBehavior,
      fontSize: fontSize,
      value: null,
      valueType: null,
      fillColor: fillColor,
      borderRadius: borderRadius,
      borderColor: borderColor,
      validationRegex: null,
      validationMessage: null,
      isRequired: null,
      onChanged: (newValue) {
        // TODO: figure out if this is okay
        cubit?.searchInList(
          searchTerm: newValue != '' ? newValue : null,
          listKey: listKey?.value,
          props: resolveParam(props),
          nestedListKey: nestedListKey?.value,
          nestedProps: resolveParam(nestedProps),
          widgetArgs: widgetArgs,
        );
      },
    );
  }
}
