import 'package:flutter/material.dart';

class TextInputTypeHelper {
  static TextInputType? get(String? type) {
    return switch (type) {
      'none' => TextInputType.none,
      'text' => TextInputType.text,
      'multiline' => TextInputType.multiline,
      'visiblePassword' => TextInputType.visiblePassword,
      'emailAddress' => TextInputType.emailAddress,
      'number' => TextInputType.number,
      'phone' => TextInputType.phone,
      'url' => TextInputType.url,
      'datetime' => TextInputType.datetime,
      _ => null,
    };
  }
}
