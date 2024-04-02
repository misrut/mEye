import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class MiBackButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'backButton';

  const MiBackButtonBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    component = {
      "component": "button",
      "type": "text",
      "icon": "arrow_back_ios_new_rounded",
      "size": 40,
      "actionName": {
        "actionType": "navigate",
        "navigationType": "pop",
      }
    };
    return factory.resolve(component, widgetArgs);
  }
}
