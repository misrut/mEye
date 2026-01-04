import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/TextInputTypeHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiDatePicker extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? format;
  final ParamDeprecated<String, String>? dateDisplayFormat; 
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>? labelBehavior; // hide, separate, inline
  final ParamDeprecated<double, num>? fontSize;
  final ParamDeprecated<String, String>? value;
  final ParamDeprecated<String, String>? valueType;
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
  String get componentName => 'datePicker';

  const MiDatePicker({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.format,
    this.dateDisplayFormat,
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

  MiDatePicker.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? format,
    String? dateDisplayFormat,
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
  })  : format = ParamDeprecated(format),
        dateDisplayFormat = ParamDeprecated(dateDisplayFormat),
        label = ParamDeprecated(label),
        labelBehavior = ParamDeprecated(labelBehavior),
        fontSize = ParamDeprecated(fontSize, DoubleHelper.get),
        value = ParamDeprecated(value),
        valueType = ParamDeprecated(valueType),
        keyboardType = ParamDeprecated(keyboardType, TextInputTypeHelper.get),
        fillColor = ParamDeprecated(fillColor, cubit?.themeRepository.helper.get),
        roundBorders = ParamDeprecated(roundBorders),
        borderRadius = ParamDeprecated(borderRadius, DoubleHelper.get),
        borderColor = ParamDeprecated(borderColor, cubit?.themeRepository.helper.get),
        focusBorderColor =
            ParamDeprecated(focusBorderColor, cubit?.themeRepository.helper.get),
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

  final Map<String, String> formatToLocaleMap = const {
    'dd/MM/yyyy': 'en_GB',
    'M/d/yyyy': 'en_US',
    'yyyy/MM/dd': 'en_ZA',
  };

  Locale get locale {
    String localeStr = formatToLocaleMap[resolveParam(format)] ?? 'en_GB';
    return Locale(localeStr.substring(0, 2), localeStr.substring(3, 5));
  }

  String formatDate(String date, String format) {
    return DateFormat(format).format(DateTime.parse(date));
  }

  // String getFormattedDate(String date) {
  //   return DateFormat.yMMMEd(locale).format(DateTime.parse(date));
  // }

  void pickDate(BuildContext context) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2030),
      locale: locale,
    );
    if (selectedDate != null) {
      if (value?.value != null) {
        String updatedValue = selectedDate.toIso8601String().substring(0, 10);
        // controller?.text = updatedValue;
        var resolvedOnChangedAction = resolveParam(onChangedAction);
        cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": value?.value,
              "value": updatedValue,
            },
            if (resolvedOnChangedAction != null) resolvedOnChangedAction
          ],
          widgetArgs: widgetArgs,
        );
      }
    }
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
        StreamBuilder(
          stream: cubit?.stream,
          builder: (context, snapshot) {
            if (controller?.text != resolveParamToString(value)) {
              String resolvedDateDisplayFormat = resolveParam(dateDisplayFormat) ?? 'dd-MM-yyyy';
              if (resolveParamToString(value) != null) {
                controller?.text = formatDate(resolveParamToString(value) ?? '', resolvedDateDisplayFormat);
              } else {
                controller?.text = '';
              }
            }
            return Stack(
              children: [
                TextFormField(
                  controller: controller,
                  cursorColor: resolveColor('accent'),
                  keyboardType: resolveParam(keyboardType),
                  validator: (value) {
                    if (resolveParam(isRequired) ?? false) {
                      if (value == null || value.isEmpty) {
                        return 'This field is required';
                      }
                    }
                    // if (resolveParam(valueType) != null && value != null) {
                    //   if (convertToType(value) == null) {
                    //     return 'Invalid ${resolveParam(label) ?? 'value'}!';
                    //   }
                    // }
                    if (value != null) {
                      var resolvedValidationRegex =
                          resolveParam(validationRegex);
                      var resolvedValidationMessage =
                          resolveParam(validationMessage);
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
                  },
                  onChanged: onChanged ?? (newValue) {},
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
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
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
                    filled: resolvedFillColor == null ? false : true,
                    fillColor: resolvedFillColor,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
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
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      pickDate(context);
                    },
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
