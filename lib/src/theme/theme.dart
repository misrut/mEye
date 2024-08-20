import 'package:flutter/material.dart';

class CustomTheme {
  static Color get bgColor => get('bgColor');

  static Color get bgColor2 => get('bgColor2');

  static Color get accent => get('accent');

  static Color get darkAccent => get('darkAccent');

  static Color get lightAccent => get('lightAccent');

  static Color get lightAccent2 => get('lightAccent2');

  static Color get green => get('green');

  static Color get red => get('red');

  static Color get t1 => get('t1');

  static Color get t2 => get('t2');

  static Color get t3 => get('t3');

  static Color get t4 => get('t4');

  static Color get t5 => get('t5');

  static Color get disabled => get('disabled');

  static Color get black => get('black');

  static Color get white => get('white');

  static Color get cardShadow => get('cardShadow');

  static Color get cardShadowGreen => get('cardShadowGreen');

  static Color get cardShadowGrey => get('cardShadowGrey');

  static Color get(String color, [String defaultColor = '']) {
    if (color.startsWith('#') && color.length == 7) {
      return Color(
          int.tryParse("FF${color.substring(1, 7)}", radix: 16) ?? 0xFF000000);
    }
    return switch (color) {
      'bgColor' => const Color(0xFFFBFBFB),
      'bgColor2' => const Color(0xFFE4EAE1),
      'accent' => const Color(0xFF008445),
      'darkAccent' => const Color(0xFF006635),
      'lightAccent' => const Color(0xFFC4EFCA),
      'lightAccent2' => const Color(0xFF6E7A6F),
      'green' => const Color(0xFF41AB19),
      'red' => const Color(0xFFFC533C),
      't1' => const Color(0xFF2E382A), 
      't2' => const Color(0xFFFFFFFF),
      't3' => const Color(0xFFCCCCCC),
      't4' => const Color(0xFF8D8D8D),
      't5' => const Color(0xFF5B5B5B),
      'disabled' => const Color(0xFFEFEFEF),
      'black' => const Color(0xFF000000),
      'white' => const Color(0xFFFFFFFF),
      'cardShadow' => const Color(0xFF000000).withOpacity(0.05),
      'cardShadowGreen' => const Color(0xFFB5FF98).withOpacity(0.25),
      'cardShadowGrey' => const Color(0xFF5B5B5B).withOpacity(0.10),
      _ => const Color(0xFF000000)
    };
  }

  static List<BoxShadow> get customBoxShadow => [
        BoxShadow(
          color: CustomTheme.cardShadowGrey,
          blurRadius: 12,
          offset: const Offset(3, 3),
        ),
      ];

  static List<BoxShadow> get customBoxShadowGrey => [
        BoxShadow(
          color: CustomTheme.cardShadowGrey,
          blurRadius: 12,
          offset: const Offset(3, 3),
        ),
      ];

    static List<BoxShadow> get shadow100 => [
        BoxShadow(
          color: CustomTheme.cardShadow,
          blurRadius: 8,
          offset: const Offset(0, 0),
        ),
      ];
  
  static List<BoxShadow> get shadow200 => [
        BoxShadow(
          color: CustomTheme.cardShadow,
          blurRadius: 10,
          offset: const Offset(2, 2),
        ),
      ];
  
  static List<BoxShadow> get shadow300 => [
        BoxShadow(
          color: CustomTheme.cardShadowGrey,
          blurRadius: 12,
          offset: const Offset(3, 3),
        ),
      ];
}

var themeJson = {
      "bgColor": "#FBFBFB",
      "bgColor2": "#FFE4EAE1",
      "accent": "#008445",
      "darkAccent": "#006635",
      "lightAccent": "#C4EFCA",
      "lightAccent2": "#6E7A6F",
      "green": "#41AB19",
      "red": "#FC533C",
      "t1": "#2E382A",
      "t2": "#FFFFFF",
      "t3": "#CCCCCC",
      "t4": "#8D8D8D",
      "t5": "#5B5B5B",
      "disabled": "#EFEFEF",
      "black": "#000000",
      "white": "#FFFFFF",
      "transparent": "transparent",
      "cardShadow": "#000000.05",
      "cardShadowGreen": "#B5FF98.25",
      "cardShadowGrey": "#5B5B5B.10",
 };
