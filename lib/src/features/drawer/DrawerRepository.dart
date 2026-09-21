import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/LayoutType.dart';
import 'package:meye/src/features/drawer/MiDrawer.dart';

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

  static bool usePermanentSidebar(LayoutType layout) =>
      layout != LayoutType.compact;

  Widget? getDrawer(MiCubit cubit, {bool permanent = false}) {
    if (_drawerWidget != null) {
      return _drawerWidget;
    } else if (_drawerConfig != null) {
      final Map config = jsonDecode(jsonEncode(_drawerConfig));
      if (permanent) {
        config['permanent'] = true;
      }
      return cubit.miFactory.build(config, cubit) ??
          MiDrawer.builder(ComponentConfig(
            cubit: cubit,
            widgetArgs: const {},
            config: config,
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
