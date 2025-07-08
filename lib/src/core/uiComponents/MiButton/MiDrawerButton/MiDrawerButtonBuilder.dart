import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiButton.dart';

class MiDrawerButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'drawerMenuButton';

  const MiDrawerButtonBuilder();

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
      "icon": "menu",
      "size": 40,
      "actionName": "openDrawer"
    };
    return factory.resolve(component, cubit, widgetArgs);
  }
}
