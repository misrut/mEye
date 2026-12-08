import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiLockedOverlay/MiLockedOverlay.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';

class MiButton extends MiStatelessWidget {
  final Param<dynamic, dynamic> action = const Param('actionName');
  final Param<dynamic, dynamic> label = const Param('label');
  final Param<dynamic, dynamic> icon = const Param('icon');
  final Param<String, String> type = const Param('type');
  final Param<double, num> borderRadius = const Param(
    'borderRadius',
    helper: DoubleHelper.get,
  );
  final Param<bool, bool> large = const Param('large');
  final Param<bool, bool> enabled = const Param('enabled');
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<Color, String> onSurfaceColor = const Param('onSurfaceColor');
  final Param<dynamic, dynamic> locked = const Param('locked');
  final Param<dynamic, dynamic> lockedAction = const Param('lockedAction');
  static const String componentName = 'button';
  @override
  String get getComponentName => componentName;

  const MiButton({super.key, required super.componentConfig});

  const MiButton.builder(ComponentConfig componentConfig, {super.key})
    : super(componentConfig: componentConfig);

  MiButton.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic actionName,
    dynamic label,
    dynamic icon,
    String? type,
    double? borderRadius,
    bool? large,
    bool? enabled,
    String? borderColor,
    String? onSurfaceColor,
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
             "actionName": actionName,
             "label": label,
             "icon": icon,
             "type": type,
             "borderRadius": borderRadius,
             "large": large,
             "enabled": enabled,
             "borderColor": borderColor,
             "onSurfaceColor": onSurfaceColor,
           },
         ),
       );

  Widget? getBody({
    dynamic label,
    dynamic icon,
    required bool large,
    required String? color,
    required String type,
    String? onSurfaceColor,
    required bool enabled,
    bool locked = false,
  }) {
    Widget? resolvedLabel;
    Map? textConfig = IMiWidgetBuilder.applyDefault(
      item: label,
      componentName: MiText.componentName,
      defaults: {
        'size': getTextSize(large: large),
        'weight': 600,
        'color': getOnSurfaceColor(
          color: color,
          onSurfaceColor: onSurfaceColor,
          type: type,
          enabled: enabled,
        ),
      },
    );
    if (textConfig != null) {
      resolvedLabel = cubit?.miFactory.build(textConfig, cubit!, widgetArgs);
    }
    Widget? resolvedIcon;
    Map? iconConfig = IMiWidgetBuilder.applyDefault(
      item: icon,
      componentName: MiIcon.componentName,
      defaults: {
        'size': getIconSize(label: label, type: type, large: large),
        'color': getOnSurfaceColor(
          color: color,
          onSurfaceColor: onSurfaceColor,
          type: type,
          enabled: enabled,
        ),
      },
    );
    if (locked) {
      resolvedIcon = Icon(
        MiLockedOverlay.icon,
        size: getIconSize(label: label, type: type, large: large),
        color: resolveColor(
          getOnSurfaceColor(
            color: color,
            onSurfaceColor: onSurfaceColor,
            type: type,
            enabled: enabled,
          ),
        ),
      );
    } else if (iconConfig != null) {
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
    var resolvedAction = resolveParam(action);
    var resolvedLabel = getRawValue(label) is String
        ? resolveParamToString(label)
        : resolveParam(label);
    var resolvedIcon = resolveParam(icon);
    var resolvedType = resolveParam(type) ?? "filled";
    var resolvedLarge = resolveParam(large) ?? false;
    var resolvedEnabled = resolveParam(enabled) ?? true;
    var resolvedColor = getRawValue(color);
    var resolvedOnSurfaceColor = getRawValue(onSurfaceColor);
    // "Lock, don't hide": a locked button is faded, shows the lock icon in
    // place of its own and runs lockedAction instead of actionName.
    final bool resolvedLocked = resolveParam(locked) == true;
    final dynamic tapAction = resolvedLocked
        ? resolveParam(lockedAction)
        : (resolvedEnabled ? resolvedAction : null);
    return GestureDetector(
      onTap: tapAction != null
          ? () {
              cubit?.invokeAction(action: tapAction, widgetArgs: widgetArgs);
            }
          : null,
      child: MiLockedOverlay.fadeIfLocked(
        locked: resolvedLocked,
        child: Container(
          decoration: BoxDecoration(
            color: resolveColor(
              getSurfaceColor(
                color: resolvedColor,
                type: resolvedType,
                enabled: resolvedEnabled,
              ),
            ),
            borderRadius: BorderRadius.circular(
              resolveParam(borderRadius) ??
                  getBorderRadius(large: resolvedLarge) ??
                  80,
            ),
            border: Border.all(
              color:
                  resolveParam(borderColor) ??
                  resolveColor(
                    getBorderColor(
                      color: resolvedColor,
                      type: resolvedType,
                      enabled: resolvedEnabled,
                    ),
                  ) ??
                  Colors.transparent,
            ),
          ),
          padding:
              resolveParam(padding) ??
              EdgeInsetsHelper.get(
                getPadding(
                  label: resolvedLabel,
                  icon: resolvedLocked ? MiLockedOverlay.icon : resolvedIcon,
                  large: resolvedLarge,
                  type: resolvedType,
                ),
              ),
          child: getBody(
            label: resolvedLabel,
            icon: resolvedIcon,
            large: resolvedLarge,
            type: resolvedType,
            color: resolvedColor,
            onSurfaceColor: resolvedOnSurfaceColor,
            enabled: resolvedEnabled,
            locked: resolvedLocked,
          ),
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
        if (large == true) {
          return [14];
        }
        return [8];
      }
    }
    return null;
  }

  String? getSurfaceColor({
    required String? color,
    required String type,
    required bool enabled,
  }) {
    if (!enabled) {
      return switch (type) {
        'filled' => 'outlineVariant',
        'outlined' => 'transparent',
        'text' => 'transparent',
        'elevated' => 'outlineVariant',
        'tonal' => 'outlineVariant',
        _ => null,
      };
    }
    return switch (type) {
      'filled' => color ?? 'accent',
      'outlined' => 'transparent',
      'text' => 'transparent',
      'elevated' => 'white',
      'tonal' => color ?? 'lightAccent',
      _ => null,
    };
  }

  String? getBorderColor({
    required String? color,
    required String type,
    required bool enabled,
  }) {
    if (!enabled) {
      return switch (type) {
        'filled' => 'outlineVariant',
        'outlined' => 'outlineVariant',
        'text' => 'transparent',
        'elevated' => 'transparent',
        'tonal' => 'transparent',
        _ => null,
      };
    }
    return switch (type) {
      'filled' => color ?? 'primary',
      'outlined' => color ?? 'accent',
      'text' => 'transparent',
      'elevated' => 'transparent',
      'tonal' => 'transparent',
      _ => null,
    };
  }

  String? getOnSurfaceColor({
    required String? color,
    required String? onSurfaceColor,
    required String type,
    required bool enabled,
  }) {
    if (!enabled) {
      return switch (type) {
        'filled' => 'white',
        'outlined' => 'outlineVariant',
        'text' => 'outlineVariant',
        'elevated' => 'outlineVariant',
        'tonal' => 'outlineVariant',
        _ => null,
      };
    }
    return switch (type) {
      'filled' => onSurfaceColor ?? 't2',
      'outlined' => onSurfaceColor ?? color ?? 'accent',
      'text' => onSurfaceColor ?? color ?? 'accent',
      'elevated' => onSurfaceColor ?? color ?? 'accent',
      'tonal' => onSurfaceColor ?? 'accentDark',
      _ => null,
    };
  }

  double? getTextSize({required bool large}) {
    if (large == true) {
      return 16;
    }
    return 15;
  }

  double? getIconSize({
    required dynamic label,
    required String type,
    required bool large,
  }) {
    if (label == null) {
      if (type == 'text') {
        return 28;
      }
      return 24;
    }
    if (large == true) {
      return 20;
    }
    return 18;
  }

  double? getBorderRadius({required bool large}) {
    if (large == true) {
      return 16;
    }
    return 80;
  }
}
