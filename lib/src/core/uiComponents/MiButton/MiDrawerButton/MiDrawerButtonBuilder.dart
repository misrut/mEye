import 'package:flutter/material.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/features/drawer/DrawerRepository.dart';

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
        // Inverse of the page layouts' own check, so the button is present
        // exactly when the nav is a dismissible drawer rather than pinned open.
        if (DrawerRepository.usePermanentSidebarIn(context)) {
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
