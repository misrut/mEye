import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';

import 'MiTableCalendar.dart';

class MiTableCalendarBuilder {
  static const String componentName = 'tableCalendar';

  const MiTableCalendarBuilder._();

  static Widget builder(ComponentConfig componentConfig) {
    return MiTableCalendar(componentConfig: componentConfig);
  }
}
