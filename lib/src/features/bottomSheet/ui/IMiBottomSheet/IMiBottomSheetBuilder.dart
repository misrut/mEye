import 'package:flutter/material.dart';

import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/DefaultBottomSheet.dart/MiDefaultBottomSheetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/MiListBottomSheet/MiListBottomSheetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/MiSelectFromListBottomSheet/MiSelectFromListBottomSheetBuilder.dart';

class IMiBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'MiBottomSheet';
  static const typeKey = 'bottomSheetType';

  const IMiBottomSheetBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    switch (component[typeKey]) {
      case MiListBottomSheetBuilder.typeValue:
        component['component'] = MiListBottomSheetBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case MiDefaultBottomSheetBuilder.typeValue:
        component['component'] = MiDefaultBottomSheetBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case MiSelectFromListBottomSheetBuilder.typeValue:
        component['component'] =
            MiSelectFromListBottomSheetBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      default:
        return const SizedBox.shrink();
    }
  }
}
