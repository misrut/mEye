import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';

abstract class IMiWidgetBuilder {
  Widget? build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  );

  const IMiWidgetBuilder();

  static Map<String, dynamic>? applyDefault({
    required dynamic item,
    required String componentName,
    required Map<String, dynamic> defaults,
  }) {
    if (item != null) {
      Map<String, dynamic>? newItem;
      if (item is String) {
        newItem = {
          'component': componentName,
          componentName: item,
        };
      } else if (item is Map<String, dynamic> &&
          item['component'] == componentName) {
        newItem = item;
      }
      if (newItem != null) {
        for (String key in defaults.keys) {
          newItem[key] = newItem[key] ?? defaults[key];
        }
        return newItem;
      }
      return null;
    }
    return null;
  }
}
