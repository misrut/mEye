import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class MiShareButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'shareButton';

  const MiShareButtonBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    component = {
      "component": "button",
      "type": "text",
      "icon": "share",
      "size": 36,
      "actionName": {
        "actionType": "navigate",
        "navigationType": "pop",
      }
    };
    return factory.resolve(component, cubit, widgetArgs);
  }
}
