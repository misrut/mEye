import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/CubitHelper.dart';
import 'package:misrut_core/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:misrut_core/src/features/gl/cubit/GLCubit.dart';

class DefaultPage extends StatefulWidget {
  static const String name = 'default';
  static const String path = '/';

  final Map<String, dynamic>? pageArgs;

  const DefaultPage({
    super.key,
    this.pageArgs,
  });

  @override
  State<DefaultPage> createState() => _DefaultPageState();
}

class _DefaultPageState extends State<DefaultPage> {
  MiCubit? cubit;

  Map resolveRoute(Map routes, String route) {
    for (String routePattern in routes.keys) {
      List<String> patternParts = routePattern.split('/');
      List<String> routeParts = route.split('/');
      if (patternParts.length != routeParts.length) {
        continue;
      }
      Map<String, dynamic> routeInfo = {};
      bool isMatch = true;
      Map<String, String> pathParams = {};
      for (int i = 0; i < patternParts.length; i++) {
        if (patternParts[i] != routeParts[i]) {
          if (!patternParts[i].startsWith(":")) {
            isMatch = false;
            break;
          } else {
            pathParams[patternParts[i].substring(1)] = routeParts[i];
          }
        }
      }
      if (isMatch) {
        routeInfo['uiConfig'] = routes[routePattern];
        routeInfo['pathParams'] = pathParams;
        return routeInfo;
      }
    }
    return routes['error'] ?? {};
  }

  @override
  void dispose() {
    super.dispose();
    // cubit?.close();
    // cubit = null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        Map<String, dynamic> pageArgs = widget.pageArgs ?? {};
        if (cubit == null) {
          Map appConfig = jsonDecode(jsonEncode(state.appConfig ?? {}));
          String? route = pageArgs['route'];
          if (route != null) {
            Map resolvedRoute = resolveRoute(appConfig["routes"], route);
            Map uiConfig = resolvedRoute['uiConfig'];
            pageArgs.addAll(resolvedRoute['pathParams']);
            cubit = CubitHelper.get(uiConfig: uiConfig, context: context);
            pageArgs["uiConfig"] = uiConfig;
          } else {
            cubit = GLCubit(context: context);
          }
        }
        return MiPage(
          key: widget.key,
          cubit: cubit!,
          pageArgs: pageArgs,
        );
      },
    );
  }
}
