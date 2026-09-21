import 'package:flutter/material.dart';
import 'package:meye/src/core/MiFactory.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

import 'package:meye/src/core/uiComponents/MiText/MiText.dart';

class TextHelper {
  static Widget? get({
    required dynamic item,
    required Map textDefault,
    required MiFactory factory,
    required MiCubit cubit,
    required Map widgetArgs,
  }) {
    if (item != null) {
      Map? text;
      if (item is String) {
        text = {
          'component': 'text',
          'text': item,
        };
      } else if (item is Map && item['component'] == MiText.componentName) {
        text = item;
      }
      if (text != null) {
        text['size'] = text['size'] ?? textDefault['size'];
        text['style'] = text['style'] ?? textDefault['style'];
        text['weight'] = text['weight'] ?? textDefault['weight'];
        text['color'] = text['color'] ?? textDefault['color'];
        text['maxLines'] = text['maxLines'] ?? textDefault['maxLines'];
        text['collapsible'] = text['collapsible'] ?? textDefault['collapsible'];
        return factory.resolve(text, cubit, widgetArgs);
      }
      return null;
    }
    return null;
  }

  static num? getSizeFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['size'];
  }

  static int? getWeightFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['weight'];
  }

  static num? getLetterSpacingFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['letterSpacing'];
  }

  static String? getLocalFontFamilyFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['localFontFamily'];
  }

  static num? getLineHeightFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['lineHeight'];
  }

  static String? getFontFamilyFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['fontFamily'];
  }

  static String? getCasingFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['casing'];
  }

  static dynamic getDecorationFromStyle(String? style, MiCubit? cubit) {
    if (style == null || cubit == null) return null;
    var themeRepository = cubit.themeRepository;
    return themeRepository.themeData['textStyles'][style]['decoration'];
  }
}
