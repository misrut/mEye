import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

import 'package:misrut_core/src/core/uiComponents/MiText/MiTextBuilder.dart';

class TextHelper {
  static Widget? get({
    required dynamic item,
    required Map textDefault,
    required MiFactory factory,
    required MiCubit cubit,
    required Map widgetArgs,
  }) {
    if (item != null) {
      Map? text;
      if (item is String) {
        text = {
          'component': 'text',
          'text': item,
        };
      } else if (item is Map &&
          item['component'] == MiTextBuilder.componentName) {
        text = item;
      }
      if (text != null) {
        text['size'] = text['size'] ?? textDefault['size'];
        text['weight'] = text['weight'] ?? textDefault['weight'];
        text['color'] = text['color'] ?? textDefault['color'];
        text['maxLines'] = text['maxLines'] ?? textDefault['maxLines'];
        text['collapsible'] = text['collapsible'] ?? textDefault['collapsible'];
        return factory.resolve(text, cubit, widgetArgs);
      }
      return null;
    }
    return null;
  }
}
