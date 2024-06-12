 import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/TextHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIconBuilder.dart';

import 'MiButton.dart';

/// Params
///
/// type: String -> {filled, outlined, text, elevated, tonal},
/// These types dictate the color of the label, icon and the button
///
/// label: String or MiText
/// It is the text part of a button. It can be used with or without icons.
///
/// icon: String, MiIcon
/// It is the icon part of a button. It can be used with or without a label. Without a label, an IconButton variation is created.
///
/// large: bool
/// Defines if the button will take the entire horizontal space available

class MiButtonBuilder extends IMiWidgetBuilder {
  static const String componentName = 'button';

  const MiButtonBuilder();

  @override
  Widget? build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    Map<String, dynamic> updatedComponent =
        Map<String, dynamic>.from(component);
    updatedComponent['label'] = TextHelper.get(
      item: updatedComponent['label'],
      textDefault: {
        'size': getTextSize(updatedComponent),
        'weight': 600,
        'color': getOnSurfaceColor(updatedComponent, updatedComponent['color']),
      },
      factory: factory,
      widgetArgs: widgetArgs,
    );
    updatedComponent['icon'] = IMiWidgetBuilder.applyDefault(
      item: updatedComponent['icon'],
      componentName: MiIconBuilder.componentName,
      defaults: {
        'size': getIconSize(updatedComponent),
        'color': getOnSurfaceColor(updatedComponent, updatedComponent['color']),
      },
    );
    updatedComponent['padding'] =
        updatedComponent['padding'] ?? getPadding(updatedComponent);
    updatedComponent['color'] =
        getSurfaceColor(updatedComponent, updatedComponent['color']);
    updatedComponent['borderRadius'] = getBorderRadius(updatedComponent);
    return MiButton(
      cubit: factory.cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          updatedComponent['color'], factory.cubit.themeRepository.helper.get),
      borderColor: Param.nullable<Color, String>(
          updatedComponent['borderColor'], factory.cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(
          updatedComponent['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          updatedComponent['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          updatedComponent['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          updatedComponent['alignment'], AlignmentHelper.get),
      height: Param.nullable<double, num>(
          updatedComponent['height'], DoubleHelper.get),
      action: Param.nullable<dynamic, String>(updatedComponent['actionName']),
      label: Param<Widget, Map>(
          factory.resolve(updatedComponent['label'], widgetArgs)),
      icon: Param<Widget, Map>(
          factory.resolve(updatedComponent['icon'], widgetArgs)),
      borderRadius: Param.nullable<double, num>(
          updatedComponent['borderRadius'], DoubleHelper.get),
      large: Param<bool, bool>(
          factory.resolve(updatedComponent['large'], widgetArgs)),
    );
  }

  List? getPadding(Map<String, dynamic> component) {
    if (component['label'] != null && component['icon'] != null) {
      if (component['large'] == true) {
        return [0, 14, 8, 14];
      }
      if (component['type'] == 'text') {
        return [12, 10, 16, 10];
      }
      return [16, 10, 24, 10];
    }
    if (component['label'] != null) {
      if (component['large'] == true) {
        return [24, 14];
      }
      if (component['type'] == 'text') {
        return [12, 10];
      }
      return [24, 10];
    }
    if (component['icon'] != null) {
      if (component['type'] == 'text') {
        return [4];
      }
      return [8];
    }
    return null;
  }

  String? getSurfaceColor(Map<String, dynamic> component, String? color) {
    return switch (component['type']) {
      'filled' => color ?? 'accent',
      'outlined' => 'transparent',
      'text' => 'transparent',
      'elevated' => 'white',
      'tonal' => 'lightAccent',
      _ => null,
    };
  }

  String? getOnSurfaceColor(Map<String, dynamic> component, String? color) {
    return switch (component['type']) {
      'filled' => 't2',
      'outlined' => color ?? 'accent',
      'text' => color ?? 'accent',
      'elevated' => color ?? 'accent',
      'tonal' => 'accentDark',
      _ => null,
    };
  }

  double? getTextSize(Map<String, dynamic> component) {
    if (component['large'] == true) {
      return 16;
    }
    return 15;
  }

  double? getIconSize(Map<String, dynamic> component) {
    if (component['label'] == null) {
      if (component['type'] == 'text') {
        return 28;
      }
      return 24;
    }
    return 18;
  }

  double? getBorderRadius(Map<String, dynamic> component) {
    if (component['large'] == true) {
      return 16;
    }
    return 80;
  }
}
