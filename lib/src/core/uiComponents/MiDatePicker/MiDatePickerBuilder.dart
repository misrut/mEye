import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiDatePicker.dart';

class MiDatePickerBuilder implements IMiWidgetBuilder {
  static const String componentName = 'datePicker';

  const MiDatePickerBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiDatePicker.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: component,
    ));
  }
}
