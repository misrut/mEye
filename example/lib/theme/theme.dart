import 'package:meye/meye.dart';

class MyTheme extends ITheme {
  @override
  Map get themeData => {
        "textField": {
          "fontSize": 14,
          "labelBehaviour": "inline",
          "borderRadius": 8,
        },
        "header": {
          "titleColor": "secondary",
          "titleStyle": "headlineMedium",
        },
        "button": {
          "borderRadius": 8,
        },
        "textStyles": {
          "displayLarge": {"size": 57, "weight": 400, "letterSpacing": -0.25},
          "displayMedium": {"size": 45, "weight": 400, "letterSpacing": 0},
          "displaySmall": {"size": 36, "weight": 400, "letterSpacing": 0},
          "headlineLarge": {"size": 32, "weight": 400, "letterSpacing": 0},
          "headlineMedium": {"size": 28, "weight": 400, "letterSpacing": 0},
          "headlineSmall": {"size": 24, "weight": 400, "letterSpacing": 0},
          "titleLarge": {"size": 22, "weight": 500, "letterSpacing": 0},
          "titleMedium": {"size": 16, "weight": 500, "letterSpacing": 0.15},
          "titleSmall": {"size": 14, "weight": 500, "letterSpacing": 0.1},
          "labelLarge": {"size": 14, "weight": 500, "letterSpacing": 0.1},
          "labelMedium": {"size": 12, "weight": 500, "letterSpacing": 0.5},
          "labelSmall": {"size": 11, "weight": 500, "letterSpacing": 0.5},
          "bodyLarge": {"size": 16, "weight": 400, "letterSpacing": 0.5},
          "bodyMedium": {"size": 14, "weight": 400, "letterSpacing": 0.25},
          "bodySmall": {"size": 12, "weight": 400, "letterSpacing": 0.4},
        },
        "colors": {
          "corePrimary": "#1565C0",
          "primary": "#1565C0",
          "onPrimary": "#FFFFFF",
          "secondary": "#455A64",
          "onSecondary": "#FFFFFF",
          "background": "#FFFFFF",
          "onBackground": "#0B0F14",
          "surface": "#FFFFFF",
          "onSurface": "#0B0F14",
          "outline": "#90A4AE",
          "transparent": "transparent",
          "black": "#000000",
          "white": "#FFFFFF"
        },
      };
}
