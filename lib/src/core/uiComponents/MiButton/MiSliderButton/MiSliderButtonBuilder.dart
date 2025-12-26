import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiSliderButton.dart';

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

class MiSliderButtonBuilder extends IMiWidgetBuilder {
  static const String componentName = 'sliderButton';

  const MiSliderButtonBuilder();

  @override
  Widget? build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSliderButton(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      action: ParamDeprecated.nullable<dynamic, String>(component['actionName']),
      label: ParamDeprecated(component['label']),
      icon: ParamDeprecated(component['icon']),
      backgroundColor: ParamDeprecated(component['backgroundColor']),
      buttonColor: ParamDeprecated(component['buttonColor']),
      vibrationFlag: ParamDeprecated(component['vibrationFlag']),
      dismissible: ParamDeprecated<bool, bool>(component['dismissible']),
      buttonText: ParamDeprecated(component['buttonText']),
      labelStyle: ParamDeprecated(component['labelStyle']),
      shimmer: ParamDeprecated.nullable<int, num>(
        component['shimmer'],
        (num? v) => v?.toInt(),
      ),
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
    );
  }
}
