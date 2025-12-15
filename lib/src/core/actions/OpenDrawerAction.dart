import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class OpenDrawerAction extends MiAction {
  static const String actionType = 'openDrawer';

  const OpenDrawerAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (Scaffold.of(cubit.context).hasDrawer) {
      Scaffold.of(cubit.context).openDrawer();
    } 
    return data;
  }
}
