import 'package:flutter/material.dart';

class CrossAxisAlignmentHelper {
  static CrossAxisAlignment? get(String? alignment) {
    return switch (alignment) {
      'start' => CrossAxisAlignment.start,
      'center' => CrossAxisAlignment.center,
      'end' => CrossAxisAlignment.end,
      'stretch' => CrossAxisAlignment.stretch,
      'baseline' => CrossAxisAlignment.baseline,
      _ => null,
    };
  }
}