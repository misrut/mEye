import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/features/drawer/MiDrawer.dart';

class DrawerRepository {
  Widget? _drawerWidget;
  Map? _drawerConfig;

  DrawerRepository({
    Widget? drawerWidget,
    Map? drawerConfig,
  })  : _drawerWidget = drawerWidget,
        _drawerConfig = drawerConfig;

  Widget? get drawerWidget => _drawerWidget;

  Map? get drawerConfig => _drawerConfig;

  Widget? getDrawer(MiCubit cubit) {
    if (_drawerWidget != null) {
      return _drawerWidget;
    } else if (_drawerConfig != null) {
      return MiDrawer.builder(ComponentConfig(
        cubit: cubit,
        widgetArgs: const {},
        config: jsonDecode(jsonEncode(_drawerConfig)),
      ));
    }
    return null;
  }

  void init({Widget? drawerWidget, Map? drawerConfig}) {
    _drawerWidget = drawerWidget;
    _drawerConfig = drawerConfig;
  }

  void clear() {
    _drawerWidget = null;
    _drawerConfig = null;
  }
}
