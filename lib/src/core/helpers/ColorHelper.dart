import 'package:flutter/material.dart';

class ColorHelper {
  final Map<String, dynamic> themeData;

  ColorHelper({required this.themeData});

  Color? get(String? color) {
    if (color is String) {
      String colorStr = color;
      if (color == 'transparent') {
        return Colors.transparent;
      }
      if (!colorStr.startsWith('#') && themeData[colorStr] != null) {
        colorStr = themeData[colorStr]!;
      }
      if (colorStr.startsWith('#')) {
        double? opacity;
        if (colorStr.split('.').length == 2) {
          opacity = double.tryParse('0.${colorStr.split('.').last}');
        }
        colorStr = colorStr.split('.').first;
        if (colorStr.length == 7) {
          int? value = int.tryParse("FF${colorStr.substring(1)}", radix: 16);
          if (value != null) {
            if (opacity != null) {
              return Color(value).withOpacity(opacity);
            } else {
              return Color(value);
            }
          }
        }
      }
    }
    return null;
  }
}
