import 'package:flutter/material.dart';

class WrapCrossAlignmentHelper {
  static WrapCrossAlignment? get(String? alignment) {
    return switch (alignment) {
      'start' => WrapCrossAlignment.start,
      'center' => WrapCrossAlignment.center,
      'end' => WrapCrossAlignment.end,
      _ => null,
    };
  }
}
