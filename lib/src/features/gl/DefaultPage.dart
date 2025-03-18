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

  final Map? pageArgs;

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
    List<String> routeParts = route.split('/');
    for (String routePattern in routes.keys) {
      List<String> patternParts = routePattern.split('/');
      if (patternParts.length != routeParts.length) {
        continue;
      }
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
      Map routeInfo = {};
      if (isMatch) {
        routeInfo['uiConfig'] = routes[routePattern];
        routeInfo['pathParams'] = pathParams;
        return routeInfo;
      }
    }
    return routes['error'] ?? {};
  }

  @override
  void initState() {
    // TODO: implement initState
    Map pageArgs = widget.pageArgs ?? {};
    if (cubit == null) {
      Map appConfig = jsonDecode(jsonEncode(context.read<AppBloc>().state.appConfig ?? {}));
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
    super.initState();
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
        Map pageArgs = widget.pageArgs ?? {};
        // if (cubit == null) {
        //   Map appConfig = jsonDecode(jsonEncode(state.appConfig ?? {}));
        //   String? route = pageArgs['route'];
        //   if (route != null) {
        //     Map resolvedRoute = resolveRoute(appConfig["routes"], route);
        //     Map uiConfig = resolvedRoute['uiConfig'];
        //     pageArgs.addAll(resolvedRoute['pathParams']);
        //     cubit = CubitHelper.get(uiConfig: uiConfig, context: context);
        //     pageArgs["uiConfig"] = uiConfig;
        //   } else {
        //     cubit = GLCubit(context: context);
        //   }
        // }
        return MiPage(
          key: widget.key,
          cubit: cubit!,
          pageArgs: pageArgs,
        );
      },
    );
  }
}
