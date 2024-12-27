import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIconBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, String>? action;
  final ParamDeprecated<dynamic, dynamic>? label;
  final ParamDeprecated<dynamic, dynamic>? icon;
  final ParamDeprecated<String, String>? type;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<bool, bool>? large;
  final ParamDeprecated<Color, String>? borderColor;

  const MiButton({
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
    required this.type,
    required this.borderRadius,
    required this.large,
    required this.borderColor,
  });

  MiButton.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? action,
    dynamic label,
    dynamic icon,
    String? type,
    double? borderRadius,
    bool? large,
    String? borderColor,
  })  : action = ParamDeprecated(action),
        label = ParamDeprecated(label),
        icon = ParamDeprecated(icon),
        type = ParamDeprecated(type),
        borderRadius = ParamDeprecated(borderRadius),
        large = ParamDeprecated(large),
        borderColor = ParamDeprecated(borderColor),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  Widget? getBody({
    dynamic label,
    dynamic icon,
    required bool large,
    required String? color,
    required String type,
  }) {
    Widget? resolvedLabel;
    Map? textConfig = IMiWidgetBuilder.applyDefault(
      item: label,
      componentName: MiText.componentName,
      defaults: {
        'size': getTextSize(large: large),
        'weight': 600,
        'color': getOnSurfaceColor(color: color, type: type),
      },
    );
    if (textConfig != null) {
      resolvedLabel = cubit?.miFactory.build(textConfig, cubit!, widgetArgs);
    }
    Widget? resolvedIcon;
    Map? iconConfig = IMiWidgetBuilder.applyDefault(
      item: icon,
      componentName: MiIconBuilder.componentName,
      defaults: {
        'size': getIconSize(label: label, type: type),
        'color': getOnSurfaceColor(color: color, type: type),
      },
    );
    if (iconConfig != null) {
      resolvedIcon = cubit?.miFactory.build(iconConfig, cubit!, widgetArgs);
    }
    if (resolvedIcon != null && resolvedLabel == null) {
      return resolvedIcon;
    }
    if (resolvedLabel != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: large ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: resolvedIcon,
          ),
          resolvedLabel,
        ],
      );
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    var action = resolveParam(this.action);
    var label = resolveParam(this.label);
    var icon = resolveParam(this.icon);
    var type = resolveParam(this.type) ?? "filled";
    var large = resolveParam(this.large) ?? false;
    var color = resolve(this.color?.value);
    return GestureDetector(
      onTap: action == null
          ? null
          : () {
              cubit?.invokeAction(
                action: action,
                widgetArgs: widgetArgs,
              );
            },
      child: Container(
        decoration: BoxDecoration(
          color: resolveColor(getSurfaceColor(color: color, type: type)),
          borderRadius: BorderRadius.circular(resolveParam(borderRadius) ??
              getBorderRadius(large: large) ??
              80),
          border: Border.all(
            color: resolveParam(borderColor) ??
                resolveColor(getBorderColor(color: color, type: type)) ??
                Colors.transparent,
          ),
        ),
        padding: resolveParam(padding) ??
            EdgeInsetsHelper.get(getPadding(
              label: label,
              icon: icon,
              large: large,
              type: type,
            )),
        child: getBody(
          label: label,
          icon: icon,
          large: large,
          type: type,
          color: color,
        ),
      ),
    );
  }

  List? getPadding({
    required dynamic label,
    required dynamic icon,
    required bool large,
    required String type,
  }) {
    if (label != null && icon != null) {
      if (large == true) {
        return [0, 14, 8, 14];
      } else if (type == 'text') {
        return [12, 10, 16, 10];
      } else {
        return [16, 10, 24, 10];
      }
    } else if (label != null) {
      if (large == true) {
        return [24, 14];
      } else if (type == 'text') {
        return [12, 10];
      } else {
        return [24, 10];
      }
    } else if (icon != null) {
      if (type == 'text') {
        return [4];
      } else {
        return [8];
      }
    }
    return null;
  }

  String? getSurfaceColor({
    required String? color,
    required String type,
  }) {
    return switch (type) {
      'filled' => color ?? 'accent',
      'outlined' => 'transparent',
      'text' => 'transparent',
      'elevated' => 'white',
      'tonal' => 'lightAccent',
      _ => null,
    };
  }

  String? getBorderColor({
    required String? color,
    required String type,
  }) {
    return switch (type) {
      'filled' => 'transparent',
      'outlined' => color ?? 'accent',
      'text' => 'transparent',
      'elevated' => 'transparent',
      'tonal' => 'transparent',
      _ => null,
    };
  }

  String? getOnSurfaceColor({
    required String? color,
    required String type,
  }) {
    return switch (type) {
      'filled' => 't2',
      'outlined' => color ?? 'accent',
      'text' => color ?? 'accent',
      'elevated' => color ?? 'accent',
      'tonal' => 'accentDark',
      _ => null,
    };
  }

  double? getTextSize({
    required bool large,
  }) {
    if (large == true) {
      return 16;
    }
    return 15;
  }

  double? getIconSize({
    required dynamic label,
    required String type,
  }) {
    if (label == null) {
      if (type == 'text') {
        return 28;
      }
      return 24;
    }
    return 18;
  }

  double? getBorderRadius({
    required bool large,
  }) {
    if (large == true) {
      return 16;
    }
    return 80;
  }
}
