import 'package:flutter/material.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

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
    return Builder(
      builder: (context) {
        final layout = ResponsiveBuilder.getLayoutType(
          MediaQuery.sizeOf(context).width,
        );
        if (layout != LayoutType.compact) {
          return const SizedBox.shrink();
        }
        component = {
          "component": "button",
          "type": "text",
          "icon": "menu",
          "size": 40,
          "actionName": "openDrawer"
        };
        return factory.resolve(component, cubit, widgetArgs);
      },
    );
  }
}
