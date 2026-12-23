import 'package:flutter/material.dart';

class TextDecorationHelper {
  static TextDecoration? get(dynamic decoration) {
    if (decoration == null) return null;
    if (decoration is String) {
      return _fromString(decoration);
    }
    if (decoration is List) {
      final decorations = decoration
          .whereType<String>()
          .map(_fromString)
          .whereType<TextDecoration>()
          .toList();
      if (decorations.isEmpty) return null;
      if (decorations.length == 1) return decorations.first;
      return TextDecoration.combine(decorations);
    }
    return null;
  }

  static TextDecoration? _fromString(String decoration) {
    return switch (decoration) {
      'none' => TextDecoration.none,
      'underline' => TextDecoration.underline,
      'overline' => TextDecoration.overline,
      'lineThrough' => TextDecoration.lineThrough,
      _ => null,
    };
  }
}
