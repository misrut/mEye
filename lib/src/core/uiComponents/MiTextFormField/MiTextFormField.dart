import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/helpers/TextInputTypeHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart';

class MiTextFormField extends MiStatelessWidget {
  final Param<String, String> label = const Param('label');
  final Param<String, String> labelBehavior = const Param(
    'labelBehavior',
  ); // hide, separate, inline
  final Param<double, num> fontSize = const Param(
    'fontSize',
    helper: DoubleHelper.get,
  );
  final Param<String, String> value = const Param('value');
  final Param<String, String> valueType = const Param(
    'valueType',
  ); // double, int
  final Param<TextInputType, String> keyboardType = const Param(
    'keyboardType',
    helper: TextInputTypeHelper.get,
  );
  final Param<Color, String> fillColor = const Param('fillColor');
  final Param<bool, bool> roundBorders = const Param('roundBorders');
  final Param<double, num> borderRadius = const Param(
    'borderRadius',
    helper: DoubleHelper.get,
  );
  final Param<double, num> borderWidth = const Param(
    'borderWidth',
    helper: DoubleHelper.get,
    defaultValue: 0.5,
  );
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<Color, String> focusBorderColor = const Param('focusBorderColor');
  final Param<bool, bool> isRequired = const Param('isRequired');
  final Param<String, String> validationRegex = const Param('validationRegex');
  final Param<String, String> validationMessage = const Param(
    'validationMessage',
  );
  final Param<bool, bool> enabled = const Param('enabled');
  final Param onChangedAction = const Param('onChangedAction');
  final Param<int, int> maxLines = const Param('maxLines');
  final Param<int, int> maxLength = const Param('maxLength');
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final TextEditingController? controller;
  final Param<String, String> controllerKey = const Param('controllerKey');
  final FocusNode? focusNode;
  final Param<String, String> helperText = const Param('helperText');
  final Param<double, num> helperFontSize = const Param(
    'helperFontSize',
    helper: DoubleHelper.get,
  );
  final Param<dynamic, dynamic> helperAction = const Param('helperAction');
  final Param<String, String> helperColor = const Param('helperColor');
  final Param<EdgeInsets, List> contentPadding = const Param(
    'contentPadding',
    helper: EdgeInsetsHelper.get,
  );
  final Param<bool, bool> isDense = const Param('isDense');

  static const String componentName = 'textField';

  @override
  String get getComponentName => componentName;

  const MiTextFormField({
    super.key,
    required super.componentConfig,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
  });

  MiTextFormField.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? label,
    String? labelBehavior,
    num? fontSize,
    String? value,
    String? valueType,
    String? keyboardType,
    int? maxLines,
    int? maxLength,
    String? fillColor,
    bool? roundBorders,
    num? borderRadius,
    num? borderWidth,
    String? borderColor,
    String? focusBorderColor,
    bool? isRequired,
    String? validationRegex,
    String? validationMessage,
    bool? enabled,
    String? onChangedAction,
    String? helperText,
    double? helperFontSize,
    dynamic helperAction,
    String? helperColor,
    this.validator,
    this.onChanged,
    this.controller,
    this.focusNode,
    List? contentPadding,
    bool? isDense,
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
             "label": label,
             "labelBehavior": labelBehavior,
             "fontSize": fontSize,
             "value": value,
             "valueType": valueType,
             "keyboardType": keyboardType,
             "maxLines": maxLines,
             "maxLength": maxLength,
             "fillColor": fillColor,
             "roundBorders": roundBorders,
             "borderRadius": borderRadius,
             "borderWidth": borderWidth,
             "borderColor": borderColor,
             "focusBorderColor": focusBorderColor,
             "isRequired": isRequired,
             "validationRegex": validationRegex,
             "validationMessage": validationMessage,
             "enabled": enabled,
             "onChangedAction": onChangedAction,
             "helperText": helperText,
             "helperFontSize": helperFontSize,
             "helperAction": helperAction,
             "helperColor": helperColor,
             "contentPadding": contentPadding,
             "isDense": isDense,
           },
         ),
       );

  const MiTextFormField.builder(ComponentConfig componentConfig, {super.key})
    : validator = null,
      onChanged = null,
      controller = null,
      focusNode = null,
      super(componentConfig: componentConfig);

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
    double resolvedBorderWidth = resolveParam(borderWidth) ?? 1;
    Color resolvedBorderColor =
        resolveParam(borderColor) ?? resolveColor('outline') ?? Colors.black;
    Color resolvedFocusBorderColor =
        resolveParam(focusBorderColor) ??
        resolveColor('accent') ??
        Colors.black;
    Color? resolvedFillColor = resolveParam(fillColor);
    var resolvedOnChangedAction = resolveParam(onChangedAction);
    cubit?.registerTextFieldController(
      key: getRawValue(value),
      widgetArgs: widgetArgs,
    );
    if (controller == null) {
      // The controller outlives a bottom sheet; make it follow the data if that changed outside the field.
      cubit?.syncTextFieldController(
        key: getRawValue(value),
        widgetArgs: widgetArgs,
      );
    }
    // cubit?.registerTextFieldFocusNode(
    //   key: getRawValue(value),
    //   widgetArgs: widgetArgs,
    // );
    // TODO: Resolve bug
    // if (resolveParamToString(value) == null && value?.value != null) {
    //   cubit?.updateData(
    //     key: value?.value,
    //     value: null,
    //     widgetArgs: widgetArgs,
    //   );
    // }
    var resolvedEnabled = resolveParam(enabled) ?? true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
        TextFormField(
          key: Key(
            "textFormField${resolveParam(label)}${widgetArgs?.toString()}",
          ),
          controller:
              controller ??
              cubit?.textFieldControllers[cubit?.getTextFieldKey(
                key: getRawValue(value),
                widgetArgs: widgetArgs,
              )],
          enabled: resolvedEnabled,
          // initialValue: resolvedInitialValue,
          cursorColor: resolveColor('accent'),
          keyboardType: resolveParam(keyboardType),
          maxLines: resolveParam(maxLines) ?? 1,
          maxLength: resolveParam(maxLength),
          autovalidateMode: resolvedOnChangedAction != null
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          validator: validate,
          onChanged:
              onChanged ??
              (newValue) {
                // TODO: figure out if this is okay
                dynamic updatedValue = newValue;
                if (updatedValue == '') {
                  updatedValue = null;
                }
                updatedValue = convertToType(updatedValue) ?? updatedValue;
                if (resolvedOnChangedAction != null) {
                  if (getRawValue(value) != null) {
                    bool validated = true;
                    validated = validate(newValue) == null;
                    cubit?.invokeAction(
                      action: [
                        {
                          "actionType": "updateData",
                          "key": getRawValue(value),
                          "value": updatedValue,
                        },
                        if (validated) resolvedOnChangedAction,
                      ],
                      widgetArgs: widgetArgs,
                    );
                  }
                } else {
                  if (getRawValue(value) != null) {
                    cubit?.invokeAction(
                      action: [
                        {
                          "actionType": "updateData",
                          "key": getRawValue(value),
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
            isDense: resolveParam(isDense),
            alignLabelWithHint: true,
            helper: resolveParam(helperText) != null
                ? MiTooltipButton.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    helperText: resolveParam(helperText),
                    fontSize: resolveParam(helperFontSize),
                    action: resolveParam(helperAction),
                    color: resolveParam(helperColor) ?? 't4',
                  )
                : const SizedBox.shrink(),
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
            floatingLabelBehavior:
                (resolveParam(labelBehavior) == "hide" ||
                    resolvedLabelBehaviour == "top")
                ? FloatingLabelBehavior.never
                : FloatingLabelBehavior.auto,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              borderSide: BorderSide(
                color: resolvedBorderColor,
                width: resolvedBorderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              borderSide: BorderSide(color: resolvedFocusBorderColor),
            ),
            filled: (!resolvedEnabled || resolvedFillColor != null)
                ? true
                : false,
            fillColor: resolvedEnabled
                ? resolvedFillColor
                : Colors.grey.withOpacity(0.15),
            contentPadding:
                resolveParam(contentPadding) ??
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
