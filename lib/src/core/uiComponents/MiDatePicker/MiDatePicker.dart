import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/TextInputTypeHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';

class MiDatePicker extends MiStatelessWidget {
  final Param<String, String> format = const Param('format');
  final Param<String, String> dateDisplayFormat =
      const Param('dateDisplayFormat');
  final Param<String, String> label = const Param('label');
  final Param<String, String> labelBehavior =
      const Param('labelBehavior'); // hide, separate, inline
  final Param<double, num> fontSize =
      const Param('fontSize', helper: DoubleHelper.get, defaultValue: 15.0);
  final Param<String, String> value = const Param('value');
  final Param<String, String> valueType = const Param('valueType');
  final Param<TextInputType, String> keyboardType =
      const Param('keyboardType', helper: TextInputTypeHelper.get);
  final Param<Color, String> fillColor = const Param('fillColor');
  final Param<bool, bool> roundBorders = const Param('roundBorders');
  final Param<double, num> borderRadius =
      const Param('borderRadius', helper: DoubleHelper.get, defaultValue: 8.0);
  final Param<Color, String> borderColor =
      const Param('borderColor', defaultValue: 't3');
  final Param<Color, String> focusBorderColor =
      const Param('focusBorderColor', defaultValue: 'accent');
  final Param<bool, bool> isRequired = const Param('isRequired');
  final Param<String, String> validationRegex = const Param('validationRegex');
  final Param<String, String> validationMessage =
      const Param('validationMessage');
  final Param<bool, bool> enabled = const Param('enabled');
  final Param<dynamic, dynamic> onChangedAction =
      const Param('onChangedAction');

  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  static const String componentName = 'datePicker';
  @override
  String get getComponentName => componentName;

  const MiDatePicker({
    super.key,
    required super.componentConfig,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
  });

  const MiDatePicker.builder(ComponentConfig componentConfig, {super.key})
      : validator = null,
        onChanged = null,
        controller = null,
        focusNode = null,
        super(componentConfig: componentConfig);

  MiDatePicker.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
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
    dynamic onChangedAction,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              "color": color,
              "width": width,
              "height": height,
              "padding": padding,
              "margin": margin,
              "alignment": alignment,
              "format": format,
              "dateDisplayFormat": dateDisplayFormat,
              "label": label,
              "labelBehavior": labelBehavior,
              "fontSize": fontSize,
              "value": value,
              "valueType": valueType,
              "keyboardType": keyboardType,
              "fillColor": fillColor,
              "roundBorders": roundBorders,
              "borderRadius": borderRadius,
              "borderColor": borderColor,
              "focusBorderColor": focusBorderColor,
              "isRequired": isRequired,
              "validationRegex": validationRegex,
              "validationMessage": validationMessage,
              "enabled": enabled,
              "onChangedAction": onChangedAction,
            },
          ),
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

  void pickDate(BuildContext context) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2030),
      locale: locale,
    );
    if (selectedDate != null) {
      final key = getRawValue(value);
      if (key != null) {
        String updatedValue = selectedDate.toIso8601String().substring(0, 10);
        var resolvedOnChangedAction = resolveParam(onChangedAction);
        cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": key,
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
    cubit?.registerTextFieldController(
      key: getRawValue(value),
      widgetArgs: widgetArgs,
    );
    final effectiveController = controller ??
        cubit?.textFieldControllers[cubit?.getTextFieldKey(
          key: getRawValue(value),
          widgetArgs: widgetArgs,
        )];

    double resolvedFontSize = resolveParam(fontSize) ?? 15;
    String resolvedLabelBehaviour = resolveParam(labelBehavior) ?? "inline";
    double resolvedBorderRadius = resolveParam(roundBorders) == true
        ? 50
        : resolveParam(borderRadius) ?? 8;
    Color resolvedBorderColor = resolveParam(borderColor) ??
        resolveColor('t3') ??
        resolveColor('outline') ??
        Colors.black;
    Color resolvedFocusBorderColor = resolveParam(focusBorderColor) ??
        resolveColor('accent') ??
        resolveColor('primary') ??
        Colors.black;
    Color? resolvedFillColor = resolveParam(fillColor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resolveParam(label) != null && resolvedLabelBehaviour == "top")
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
            if (effectiveController?.text != resolveParamToString(value)) {
              String resolvedDateDisplayFormat =
                  resolveParam(dateDisplayFormat) ?? 'dd-MM-yyyy';
              if (resolveParamToString(value) != null) {
                effectiveController?.text = formatDate(
                    resolveParamToString(value)!, resolvedDateDisplayFormat);
              } else {
                effectiveController?.text = '';
              }
            }
            return Stack(
              children: [
                TextFormField(
                  controller: effectiveController,
                  cursorColor: resolveColor('accent'),
                  keyboardType: resolveParam(keyboardType),
                  validator: (value) {
                    if (resolveParam(isRequired) ?? false) {
                      if (value == null || value.isEmpty) {
                        return 'This field is required';
                      }
                    }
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
                    label: resolveParam(label) != null
                        ? Row(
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
                          )
                        : null,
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
                    ),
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
