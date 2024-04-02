import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class MiShareButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'shareButton';

  const MiShareButtonBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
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
    return factory.resolve(component, widgetArgs);
  }
}
