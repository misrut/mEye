import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/TextInputTypeHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiTextFormField extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>?
      labelBehavior; // hide, separate, inline
  final ParamDeprecated<double, num>? fontSize;
  final ParamDeprecated<String, String>? value;
  final ParamDeprecated<String, String>? valueType; // double, int
  final ParamDeprecated<TextInputType, String>? keyboardType;
  final ParamDeprecated<Color, String>? fillColor;
  final ParamDeprecated<bool, bool>? roundBorders;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<Color, String>? borderColor;
  final ParamDeprecated<Color, String>? focusBorderColor;
  final ParamDeprecated<bool, bool>? isRequired;
  final ParamDeprecated<String, String>? validationRegex;
  final ParamDeprecated<String, String>? validationMessage;
  final ParamDeprecated<bool, bool>? enabled;
  final ParamDeprecated? onChangedAction;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  String get componentName => 'textField';

  const MiTextFormField({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.label,
    this.labelBehavior,
    this.fontSize,
    this.value,
    this.valueType,
    this.keyboardType,
    this.fillColor,
    this.roundBorders,
    this.borderRadius,
    this.borderColor,
    this.focusBorderColor,
    this.isRequired,
    this.validationRegex,
    this.validationMessage,
    this.enabled,
    this.onChangedAction,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
  });

  MiTextFormField.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? label,
    String? labelBehavior,
    double? fontSize,
    String? value,
    String? valueType,
    String? keyboardType,
    String? fillColor,
    bool? roundBorders,
    num? borderRadius,
    String? borderColor,
    String? focusBorderColor,
    bool? isRequired,
    String? validationRegex,
    String? validationMessage,
    bool? enabled,
    String? onChangedAction,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
  })  : label = ParamDeprecated(label),
        labelBehavior = ParamDeprecated(labelBehavior),
        fontSize = ParamDeprecated(fontSize, DoubleHelper.get),
        value = ParamDeprecated(value),
        valueType = ParamDeprecated(valueType),
        keyboardType = ParamDeprecated(keyboardType, TextInputTypeHelper.get),
        fillColor =
            ParamDeprecated(fillColor, cubit?.themeRepository.helper.get),
        roundBorders = ParamDeprecated(roundBorders),
        borderRadius = ParamDeprecated(borderRadius, DoubleHelper.get),
        borderColor =
            ParamDeprecated(borderColor, cubit?.themeRepository.helper.get),
        focusBorderColor = ParamDeprecated(
            focusBorderColor, cubit?.themeRepository.helper.get),
        isRequired = ParamDeprecated(isRequired),
        validationRegex = ParamDeprecated(validationRegex),
        validationMessage = ParamDeprecated(validationMessage),
        enabled = ParamDeprecated(enabled),
        onChangedAction = ParamDeprecated(onChangedAction),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  dynamic convertToType(String? value) {
    if (value == null) {
      return null;
    }
    var resolvedValueType = resolveParam(valueType);
    if (resolvedValueType == 'int') {
      return int.tryParse(value);
    } else if (resolvedValueType == 'double') {
      return double.tryParse(value);
    }
  }

  String? validate(String? value) {
    if (value == '') {
      value = null;
    }
    if (resolveParam(isRequired) ?? false) {
      if (value == null || value.isEmpty) {
        return 'This field is required';
      }
    }
    if (resolveParam(valueType) != null && value != null) {
      if (convertToType(value) == null) {
        return 'Invalid ${resolveParam(label) ?? 'value'}!';
      }
    }
    if (value != null) {
      var resolvedValidationRegex = resolveParam(validationRegex);
      var resolvedValidationMessage = resolveParam(validationMessage);
      if (resolvedValidationRegex is String) {
        RegExp regExp = RegExp(resolvedValidationRegex);
        if (!regExp.hasMatch(value)) {
          if (resolvedValidationMessage != null) {
            return resolvedValidationMessage;
          }
          return 'Invalid ${resolveParam(label) ?? 'value'}!';
        }
      }
    }
    if (validator != null) {
      return validator!(value ?? '');
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    double resolvedFontSize = resolveParam(fontSize) ?? 15;
    String resolvedLabelBehaviour = resolveParam(labelBehavior) ?? "inline";
    double resolvedBorderRadius = resolveParam(roundBorders) == true
        ? 50
        : resolveParam(borderRadius) ?? 8;
    Color resolvedBorderColor =
        resolveParam(borderColor) ?? resolveColor('outline') ?? Colors.black;
    Color resolvedFocusBorderColor = resolveParam(focusBorderColor) ??
        resolveColor('accent') ??
        Colors.black;
    Color? resolvedFillColor = resolveParam(fillColor);
    var resolvedOnChangedAction = resolveParam(onChangedAction);
    // TODO: Resolve bug
    // if (resolveParamToString(value) == null && value?.value != null) {
    //   cubit?.updateData(
    //     key: value?.value,
    //     value: null,
    //     widgetArgs: widgetArgs,
    //   );
    // }
    var resolvedInitialValue = resolveParamToString(value);
    var resolvedEnabled = resolveParam(enabled) ?? true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && resolvedLabelBehaviour == "top")
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Row(
              children: [
                Text(
                  resolveParam(label)!,
                  style: TextStyle(
                    color: resolveColor('t4'),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                !(resolveParam(isRequired) ?? false)
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          '*',
                          style: TextStyle(
                            color: resolveColor('red'),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        TextFormField(
          key: Key("textFormField${resolveParam(label).hashCode}"),
          controller: controller,
          enabled: resolvedEnabled,
          initialValue: resolvedInitialValue,
          cursorColor: resolveColor('accent'),
          keyboardType: resolveParam(keyboardType),
          autovalidateMode: resolvedOnChangedAction != null
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          validator: validate,
          onChanged: onChanged ??
              (newValue) {
                // TODO: figure out if this is okay
                dynamic updatedValue = newValue;
                if (updatedValue == '') {
                  updatedValue = null;
                }
                updatedValue = convertToType(updatedValue) ?? updatedValue;
                if (resolvedOnChangedAction != null) {
                  if (value?.value != null) {
                    bool validated = true;
                    validated = validate(newValue) == null;
                    cubit?.invokeAction(
                      action: [
                        {
                          "actionType": "updateData",
                          "key": value?.value,
                          "value": updatedValue,
                        },
                        if (validated) resolvedOnChangedAction,
                      ],
                      widgetArgs: widgetArgs,
                    );
                  }
                } else {
                  if (value?.value != null) {
                    cubit?.invokeAction(
                      action: [
                        {
                          "actionType": "updateData",
                          "key": value?.value,
                          "value": updatedValue,
                        },
                      ],
                      widgetArgs: widgetArgs,
                    );
                  }
                }
              },
          focusNode: focusNode,
          style: TextStyle(
            color: resolveColor('t1'),
            fontSize: resolvedFontSize,
            fontWeight: FontWeight.w400,
          ),
          decoration: InputDecoration(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  resolveParam(label)!,
                  style: TextStyle(
                    fontSize: resolvedFontSize,
                    fontWeight: FontWeight.w400,
                    color: resolveColor('t4'),
                  ),
                ),
                !(resolveParam(isRequired) ?? false)
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Text(
                          '*',
                          style: TextStyle(
                            fontSize: resolvedFontSize,
                            fontWeight: FontWeight.w400,
                            color: resolveColor('red'),
                          ),
                        ),
                      ),
              ],
            ),
            labelStyle: TextStyle(
              fontSize: resolvedFontSize,
              fontWeight: FontWeight.w400,
              color: resolveColor('t4'),
            ),
            floatingLabelBehavior: resolveParam(labelBehavior) == "hide"
                ? FloatingLabelBehavior.never
                : FloatingLabelBehavior.auto,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              borderSide: BorderSide(
                color: resolvedBorderColor,
                width: 0.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              borderSide: BorderSide(
                color: resolvedFocusBorderColor,
              ),
            ),
            filled:
                (!resolvedEnabled || resolvedFillColor != null) ? true : false,
            fillColor: resolvedEnabled
                ? resolvedFillColor
                : Colors.grey.withOpacity(0.15),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              // borderSide: BorderSide.none,
            ),
            // enabledBorder: OutlineInputBorder(
            //   borderRadius: BorderRadius.circular(15),
            //   borderSide: BorderSide.none,
            // ),
            // focusedBorder: OutlineInputBorder(
            //   borderRadius: BorderRadius.circular(15),
            //   borderSide: BorderSide(color: CustomTheme.red, width: 2),
            // ),
          ),
        ),
      ],
    );
  }
}
