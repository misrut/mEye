import 'package:flutter/material.dart';

class DrawerRepository {
  Widget? _drawer;

  DrawerRepository({
    Widget? drawer,
  })  : _drawer = drawer;

  Widget? get drawer => _drawer;

  void getDrawer() {
    // TODO: call api and fetch drawer
  }

  void clear() {
    _drawer = null;
  }
}
