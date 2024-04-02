import 'package:flutter/material.dart';

class EdgeInsetsHelper {
  static EdgeInsets? get(List? padding) {
    if (padding != null) {
      padding = padding.map((e) => double.tryParse(e.toString()) ?? 0).toList();
      return switch (padding.length) {
        1 => EdgeInsets.all(padding[0]),
        2 => EdgeInsets.symmetric(
            horizontal: padding[0],
            vertical: padding[1],
          ),
        4 => EdgeInsets.fromLTRB(
            padding[0],
            padding[1],
            padding[2],
            padding[3],
          ),
        _ => null,
      };
    }
    return null;
  }
}
