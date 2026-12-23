import 'package:flutter/material.dart';

class WrapAlignmentHelper {
  static WrapAlignment? get(String? alignment) {
    return switch (alignment) {
      'start' => WrapAlignment.start,
      'center' => WrapAlignment.center,
      'end' => WrapAlignment.end,
      'spaceBetween' => WrapAlignment.spaceBetween,
      'spaceAround' => WrapAlignment.spaceAround,
      'spaceEvenly' => WrapAlignment.spaceEvenly,
      _ => null,
    };
  }
}