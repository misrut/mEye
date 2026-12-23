import 'package:flutter/material.dart';

class AxisHelper {
  static Axis? get(String? axis) {
    return switch (axis) {
      'horizontal' => Axis.horizontal,
      'vertical' => Axis.vertical,
      _ => null,
    };
  }
}