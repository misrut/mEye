import 'package:flutter/material.dart';

class MainAxisAlignmentHelper {
  static MainAxisAlignment? get(String? alignment) {
    return switch (alignment) {
      'start' => MainAxisAlignment.start,
      'center' => MainAxisAlignment.center,
      'end' => MainAxisAlignment.end,
      'spaceBetween' => MainAxisAlignment.spaceBetween,
      'spaceAround' => MainAxisAlignment.spaceAround,
      'spaceEvenly' => MainAxisAlignment.spaceEvenly,
      _ => null,
    };
  }
}