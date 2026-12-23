import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiCheckbox.dart';

class MiCheckboxBuilder implements IMiWidgetBuilder {
  static const componentName = 'checkbox';

  const MiCheckboxBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiCheckbox.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: component,
    ));
  }
}
