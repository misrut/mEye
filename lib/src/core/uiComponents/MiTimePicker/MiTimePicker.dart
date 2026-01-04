import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiTimePicker extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? format;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>? labelBehavior;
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
  String get componentName => 'timePicker';

  const MiTimePicker({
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

  String formatTime(String? isoTime, String format) {
    if (isoTime == null || isoTime.isEmpty) return '';

    final timeParts = isoTime.split(':');
    if (timeParts.length < 2) return '';

    final hour = int.tryParse(timeParts[0]) ?? 0;
    final minute = int.tryParse(timeParts[1]) ?? 0;

    if (format == '24hr') {
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } else {
      int displayHour = hour % 12 == 0 ? 12 : hour % 12;
      String period = hour >= 12 ? 'PM' : 'AM';
      return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
    }
  }

  void pickTime(BuildContext context) async {
    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (selectedTime != null) {
      String isoTime =
          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00';
      String timeFormat = resolveParam(format) ?? '12hr';

      String formattedTime = formatTime(isoTime, timeFormat);

      if (controller != null) {
        controller!.text = formattedTime;
      }
      if (value?.value != null) {
        cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": value?.value,
              "value": isoTime,
            },
            if (onChangedAction != null) resolveParam(onChangedAction),
          ],
          widgetArgs: widgetArgs,
        );
      }
      if (onChanged != null) {
        onChanged!(isoTime);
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
                String timeFormat = resolveParam(format) ?? '12hr';
                controller?.text =
                    formatTime(resolveParamToString(value), timeFormat);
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
                            resolveParam(label) ?? '',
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
                        borderRadius:
                            BorderRadius.circular(resolvedBorderRadius),
                        borderSide: BorderSide(
                          color: resolvedBorderColor,
                          width: 0.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(resolvedBorderRadius),
                        borderSide: BorderSide(
                          color: resolvedFocusBorderColor,
                        ),
                      ),
                      filled: resolvedFillColor != null,
                      fillColor: resolvedFillColor,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(resolvedBorderRadius),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                    ),
                  ),
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        pickTime(context);
                      },
                      child: Container(
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ],
              );
            }),
      ],
    );
  }
}
