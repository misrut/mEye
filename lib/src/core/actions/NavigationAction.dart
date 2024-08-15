import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class NavigationAction extends MiAction {
  static const String actionType = 'navigate';

  const NavigationAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    Map? pageArgs = resolve(action['pageArgs'], cubit, data, widgetArgs,
        deep: true, canReturnNull: true);
    Map? popArgs = resolve(action['popArgs'], cubit, data, widgetArgs,
        deep: true, canReturnNull: true);
    String? pageUrl = resolve(action['pageUrl'], cubit, data, widgetArgs);
    String? pageName = resolve(action['pageName'], cubit, data, widgetArgs);
    BuildContext? context = cubit.context;
    switch (action['navigationType']) {
      case 'push':
        dynamic popData;
        if (pageUrl != null) {
          popData = await GoRouter.of(context).push(
            pageUrl,
            extra: pageArgs?.cast<String, dynamic>(),
          );
        } else {
          popData = await GoRouter.of(context).pushNamed(
            pageName!,
            extra: pageArgs?.cast<String, dynamic>(),
          );
        }
        if (popData != null) {
          updateValue(
            key: action['popDataKey'],
            value: popData,
            data: data,
            widgetArgs: {},
          );
        }
        if (action['refresh'] == true) {
          cubit.init();
        } else if (action['onPopAction'] != null) {
          data = await cubit.resolveAction(
            action: action['onPopAction'],
            data: data,
            widgetArgs: widgetArgs,
          );
        }
        break;
      case 'go':
        if (context.mounted) {
          if (pageUrl != null) {
            GoRouter.of(context).go(
              pageUrl,
              extra: pageArgs,
            );
          } else {
            GoRouter.of(context).goNamed(
              pageName!,
              extra: pageArgs,
            );
          }
        }
        break;
      case 'replace':
        if (context.mounted) {
          if (pageUrl != null) {
            GoRouter.of(context).replace(
              pageUrl,
              extra: pageArgs,
            );
          } else {
            GoRouter.of(context).replaceNamed(
              pageName!,
              extra: pageArgs,
            );
          }
        }
        break;
      case 'pushReplacement':
        if (context.mounted) {
          if (pageUrl != null) {
            GoRouter.of(context).pushReplacement(
              pageUrl,
              extra: pageArgs?.cast<String, dynamic>(),
            );
          } else {
            GoRouter.of(context).pushReplacementNamed(
              pageName!,
              extra: pageArgs?.cast<String, dynamic>(),
            );
          }
        }
        break;
      case 'pop':
        if (context.mounted) {
          GoRouter.of(context).pop(popArgs);
        }
        break;
    }
    return data;
  }
}
