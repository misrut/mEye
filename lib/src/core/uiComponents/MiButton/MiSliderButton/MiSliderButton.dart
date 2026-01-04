import 'package:flutter/material.dart';
import 'package:slider_button/slider_button.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiSliderButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, dynamic>? action;
  final ParamDeprecated<dynamic, dynamic>? label;
  final ParamDeprecated<dynamic, dynamic>? icon;
  final ParamDeprecated<String, String>? backgroundColor;
  final ParamDeprecated<String, String>? buttonColor;
  // Remove the problematic parameter and handle it differently
  final ParamDeprecated<String, String>? vibrationFlag;
  final ParamDeprecated<bool, bool>? dismissible;
  final ParamDeprecated<String, String>? buttonText;
  final ParamDeprecated<String, String>? labelStyle;
  final ParamDeprecated<int, num>? shimmer;

  const MiSliderButton({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.action,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.buttonColor,
    required this.vibrationFlag,
    required this.dismissible,
    required this.buttonText,
    required this.labelStyle,
    required this.shimmer,
  });

  MiSliderButton.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic action,
    dynamic label,
    dynamic icon,
    String? backgroundColor,
    String? buttonColor,
    String? vibrationFlag,
    bool? dismissible,
    String? buttonText,
    String? labelStyle,
    num? shimmer,
  })  : action = ParamDeprecated(action),
        label = ParamDeprecated(label),
        icon = ParamDeprecated(icon),
        backgroundColor = ParamDeprecated(backgroundColor),
        buttonColor = ParamDeprecated(buttonColor),
        vibrationFlag = ParamDeprecated(vibrationFlag),
        dismissible = ParamDeprecated(dismissible),
        buttonText = ParamDeprecated(buttonText),
        labelStyle = ParamDeprecated(labelStyle),
        shimmer = ParamDeprecated(shimmer),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  Widget? getButtonChild({
    dynamic icon,
    String? buttonText,
  }) {
    // If buttonText is provided, return text widget
    if (buttonText != null && buttonText.isNotEmpty) {
      return Text(
        buttonText,
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    // If icon is provided, build MiIcon
    if (icon != null) {
      Map? iconConfig = IMiWidgetBuilder.applyDefault(
        item: icon,
        componentName: MiIcon.componentName,
        defaults: {
          'size': 24.0,
          'color': 'white',
        },
      );
      if (iconConfig != null) {
        return cubit?.miFactory.build(iconConfig, cubit!, widgetArgs);
      }
    }

    // Default icon
    return const Icon(
      Icons.arrow_forward,
      color: Colors.white,
      size: 24.0,
    );
  }

  Widget? getLabelWidget({
    dynamic label,
    String? labelStyle,
  }) {
    if (label != null) {
      Map? textConfig = IMiWidgetBuilder.applyDefault(
        item: label,
        componentName: MiText.componentName,
        defaults: {
          'size': 18.0,
          'weight': 600,
          'color': labelStyle ?? 'black',
          'align': 'center',
        },
      );
      if (textConfig != null) {
        return cubit?.miFactory.build(textConfig, cubit!, widgetArgs);
      }
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    final action = resolveParam(this.action);
    final label = resolveParam(this.label);
    final icon = resolveParam(this.icon);
    final buttonText = resolveParam(this.buttonText);
    final dismissible = resolveParam(this.dismissible) ?? false;
    final vibrationFlag = resolveParam(this.vibrationFlag);
    final labelStyle = resolveParam(this.labelStyle);
    final shimmer = resolveParam(this.shimmer) ?? 0;

    final backgroundColorValue = resolveParam(this.backgroundColor) ?? 'accent';
    final buttonColorValue = resolveParam(this.buttonColor) ?? 'accentDark';

    final backgroundColor =
        resolveColor(backgroundColorValue) ?? Theme.of(context).primaryColor;
    final buttonColor =
        resolveColor(buttonColorValue) ?? Theme.of(context).primaryColorDark;

    final labelWidget = getLabelWidget(
      label: label,
      labelStyle: labelStyle,
    );

    final buttonChild = getButtonChild(
      icon: icon,
      buttonText: buttonText,
    );

    // Fixed button size to avoid type conversion issues
    const double buttonSize = 60.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: resolveParam(height),
          alignment: resolveParam(alignment) ?? Alignment.center,
          child: SliderButton(
            action: () async {
              if (action != null) {
                await cubit?.invokeAction(
                  action: action,
                  widgetArgs: widgetArgs,
                );
              }
        
              return Future<bool?>.value(dismissible);
            },
            label: Center(
              child: labelWidget ??
                  const Text(
                    "Slide to confirm",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: 17,
                    ),
                  ),
            ),
            icon: buttonChild ??
                const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 24.0,
                ),
            width: resolveParam(width)?.toDouble() ?? constraints.maxWidth,
            radius: 20, // Fixed radius
            buttonSize: buttonSize,
            backgroundColor: backgroundColor,
            buttonColor: buttonColor,
            highlightedColor: Colors.white,
            baseColor: Colors.black,
            vibrationFlag: vibrationFlag == "true" || vibrationFlag == "1",
            shimmer: shimmer > 0,
          ),
        );
      }
    );
  }
}
