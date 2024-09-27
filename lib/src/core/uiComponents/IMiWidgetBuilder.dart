import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';

abstract class IMiWidgetBuilder {
  Widget? build(
    Map component,
    MiFactory factory,
    Map widgetArgs,
  );

  const IMiWidgetBuilder();

  static Map? applyDefault({
    required dynamic item,
    required String componentName,
    required Map defaults,
  }) {
    if (item != null) {
      Map? newItem;
      if (item is String) {
        newItem = {
          'component': componentName,
          componentName: item,
        };
      } else if (item is Map &&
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
