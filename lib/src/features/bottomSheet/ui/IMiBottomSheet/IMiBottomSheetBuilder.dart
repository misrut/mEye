import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/DefaultBottomSheet.dart/MiDefaultBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/MiListBottomSheet/MiListBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/MiSelectFromListBottomSheet/MiSelectFromListBottomSheetBuilder.dart';

class IMiBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'MiBottomSheet';
  static const typeKey = 'bottomSheetType';

  const IMiBottomSheetBuilder();

  @override

  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    switch (component[typeKey]) {
      case MiListBottomSheetBuilder.typeValue:
        component['component'] = MiListBottomSheetBuilder.componentName;
        return factory.resolve(component, widgetArgs);
      case MiDefaultBottomSheetBuilder.typeValue:
        component['component'] = MiDefaultBottomSheetBuilder.componentName;
        return factory.resolve(component, widgetArgs);
      case MiSelectFromListBottomSheetBuilder.typeValue:
        component['component'] = MiSelectFromListBottomSheetBuilder.componentName;
        return factory.resolve(component, widgetArgs);
      default:
        return const SizedBox.shrink();
    }
  }
}
