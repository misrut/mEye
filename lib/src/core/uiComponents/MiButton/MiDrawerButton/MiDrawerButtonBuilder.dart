import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class MiDrawerButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'drawerMenuButton';

  const MiDrawerButtonBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    component = {
      "component": "button",
      "type": "text",
      "icon": "menu",
      "size": 40,
      "actionName": "openDrawer"
    };
    return factory.resolve(component, widgetArgs);
  }
}
