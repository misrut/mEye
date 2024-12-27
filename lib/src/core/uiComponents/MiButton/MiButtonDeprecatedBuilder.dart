import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/TextHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIconBuilder.dart';

import 'MiButtonDeprecated.dart';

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
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    Map updatedComponent = Map.from(component);
    updatedComponent['label'] = TextHelper.get(
      item: updatedComponent['label'],
      textDefault: {
        'size': getTextSize(updatedComponent),
        'weight': 600,
        'color': getOnSurfaceColor(updatedComponent, updatedComponent['color']),
      },
      factory: factory,
      cubit: cubit,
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
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          updatedComponent['color'], cubit.themeRepository.helper.get),
      borderColor: ParamDeprecated.nullable<Color, String>(
          updatedComponent['borderColor'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(
          updatedComponent['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          updatedComponent['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          updatedComponent['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          updatedComponent['alignment'], AlignmentHelper.get),
      height: ParamDeprecated.nullable<double, num>(
          updatedComponent['height'], DoubleHelper.get),
      action: ParamDeprecated.nullable<dynamic, String>(
          updatedComponent['actionName']),
      label: ParamDeprecated<Widget, Map>(
          factory.resolve(updatedComponent['label'], cubit, widgetArgs)),
      icon: ParamDeprecated<Widget, Map>(
          factory.resolve(updatedComponent['icon'], cubit, widgetArgs)),
      borderRadius: ParamDeprecated.nullable<double, num>(
          updatedComponent['borderRadius'], DoubleHelper.get),
      large: ParamDeprecated<bool, bool>(
          factory.resolve(updatedComponent['large'], cubit, widgetArgs)),
    );
  }

  List? getPadding(Map component) {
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

  String? getSurfaceColor(Map component, String? color) {
    return switch (component['type']) {
      'filled' => color ?? 'accent',
      'outlined' => 'transparent',
      'text' => 'transparent',
      'elevated' => 'white',
      'tonal' => 'lightAccent',
      _ => null,
    };
  }

  String? getOnSurfaceColor(Map component, String? color) {
    return switch (component['type']) {
      'filled' => 't2',
      'outlined' => color ?? 'accent',
      'text' => color ?? 'accent',
      'elevated' => color ?? 'accent',
      'tonal' => 'accentDark',
      _ => null,
    };
  }

  double? getTextSize(Map component) {
    if (component['large'] == true) {
      return 16;
    }
    return 15;
  }

  double? getIconSize(Map component) {
    if (component['label'] == null) {
      if (component['type'] == 'text') {
        return 28;
      }
      return 24;
    }
    return 18;
  }

  double? getBorderRadius(Map component) {
    if (component['large'] == true) {
      return 16;
    }
    return 80;
  }
}
