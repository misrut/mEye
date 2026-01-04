import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart';

class MiToggleSwitch extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, String>? value;
  final ParamDeprecated<bool, bool>? defaultBoolState;
  final ParamDeprecated<dynamic, String>? trueValue;
  final ParamDeprecated<dynamic, String>? falseValue;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<bool, bool>? tile;
  final ParamDeprecated<Color, String>? activeColor;
  final ParamDeprecated<Color, String>? inactiveColor;
  final ParamDeprecated<dynamic, String>? action;
  final ParamDeprecated<String, String>? helperText;
  final ParamDeprecated<String, String>? helperColor;
  final ParamDeprecated<dynamic, dynamic>? helperAction;
  final ParamDeprecated<int, int>? helperFontSize;
  final ParamDeprecated<bool, bool>? showHelper;

  const MiToggleSwitch({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.value,
    required this.defaultBoolState,
    required this.trueValue,
    required this.falseValue,
    required this.label,
    required this.tile,
    required this.activeColor,
    required this.inactiveColor,
    required this.action,
    this.helperText,
    this.helperColor,
    this.helperAction,
    this.helperFontSize,
    this.showHelper,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        var resolvedValue = resolveParam(value);
        bool finalValue = resolveParam(defaultBoolState) ?? false;
        bool customTrueFalse = (resolveParam(trueValue) != null ||
            resolveParam(falseValue) != null);
        if (customTrueFalse) {
          if (resolveParam(trueValue) == resolvedValue) {
            finalValue = true;
          } else {
            finalValue = false;
          }
        } else {
          if (resolvedValue != null) {
            finalValue = resolvedValue;
          }
        }
        if (resolvedValue == null) {
          if (customTrueFalse) {
            cubit?.updateData(
              key: value?.value,
              value: finalValue
                  ? resolveParam(trueValue)
                  : resolveParam(falseValue),
              widgetArgs: widgetArgs,
            );
          } else {
            cubit?.updateData(
              key: value?.value,
              value: finalValue,
              widgetArgs: widgetArgs,
            );
          }
        }
        bool isTile = resolveParam(tile) ?? false;
        Widget toggleButton = Center(
          child: FlutterSwitch(
            value: finalValue,
            width: 40,
            height: 20,
            borderRadius: 30,
            padding: 3,
            toggleSize: 14,
            activeColor: resolveParam(activeColor) ??
                resolveColor('green') ??
                Colors.green,
            inactiveColor: resolveParam(inactiveColor) ??
                resolveColor('red') ??
                Colors.red,
            onToggle: (newValue) {
              // TODO: figure out if this is okay
              if (customTrueFalse) {
                cubit?.updateData(
                  key: value?.value,
                  value: newValue
                      ? resolveParam(trueValue)
                      : resolveParam(falseValue),
                  widgetArgs: widgetArgs,
                );
              } else {
                cubit?.updateData(
                  key: value?.value,
                  value: newValue,
                  widgetArgs: widgetArgs,
                );
              }
              cubit?.invokeAction(
                action: resolveParam(action),
                widgetArgs: widgetArgs,
              );
            },
          ),
        );
        Widget labelWidget = Text(
          resolveParam(label) ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: finalValue
                ? resolveParam(activeColor)
                : resolveParam(inactiveColor),
            fontSize: isTile ? 16 : 12,
            fontWeight: FontWeight.w400,
          ),
        );
        if (isTile) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (resolveParam(showHelper) == true)
                MiTooltipButton.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  action: resolveParam(helperAction),
                  color: resolveParam(helperColor) ?? 't4',
                ),
              const SizedBox(width: 6),
              if (resolveParam(label) != null) labelWidget,
              const Spacer(),
              toggleButton,
            ],
          );
        }
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            toggleButton,
            if (resolveParam(label) != null)
              Container(
                padding: const EdgeInsets.only(top: 4),
                width: resolveParam(width) ?? 45,
                // TODO: migrate to MiText (add TextAlign)
                child: labelWidget,
              ),
          ],
        );
      },
    );
  }
}
