import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class MiSearchField extends MiStatelessWidget {
  final Param<String, String>? label;
  final Param<String, String>? labelBehavior; // hide, separate, inline
  final Param<double, num>? fontSize;
  // final Param<String, String>? value;
  // final Param<TextInputType, String>? valueType;
  final Param<Color, String>? fillColor;
  final Param<double, num>? borderRadius;
  final Param<Color, String>? borderColor;
  final Param<Color, String>? focusBorderColor;
  // final Param<bool, bool>? isRequired;
  // final Param<String, String>? validationRegex;
  // final Param<String, String>? validationMessage;
  // final String? Function(String?)? validator;
  // final void Function(String?)? onChanged;
  // final TextEditingController? controller;
  // final FocusNode? focusNode;
  final Param<String, String>? listKey;
  final Param<List, List>? props;
  final Param<String, String>? nestedListKey;
  final Param<List, List>? nestedProps;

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
    return MiTextFormField.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: padding?.value,
      margin: margin?.value,
      alignment: alignment?.value,
      color: color?.value,
      width: width?.value,
      height: height?.value,
      label: label?.value,
      labelBehavior: labelBehavior?.value,
      fontSize: fontSize?.value,
      value: null,
      valueType: null,
      fillColor: fillColor?.value,
      borderRadius: borderRadius?.value,
      borderColor: borderColor?.value,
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
