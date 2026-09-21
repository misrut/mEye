import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDropdown.dart';

class MiDropdownBuilder implements IMiWidgetBuilder {
  static const String componentName = 'dropdown';

  const MiDropdownBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDropdown.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: component,
    ));
  }
}
