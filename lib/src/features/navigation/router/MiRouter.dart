import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/MiAppWrapper.dart';
import 'package:misrut_core/src/core/repositories/AppRepository.dart';
import 'package:misrut_core/src/core/uiComponents/MiReorderList/MiReorderListPage.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListPage.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/features/auth/ui/MiAuthWrapper.dart';
import 'package:misrut_core/src/features/gl/DefaultPage.dart';
import 'package:provider/provider.dart';

class MiRouter {
  final _rootNavigatorKey = GlobalKey<NavigatorState>();

  MiRouter();

  String get initialRoute => '/home';

  String? authRedirect(
    BuildContext context,
    AppState appState,
    GoRouterState routerState,
    Map? pageConfig,
  ) {
    if (pageConfig != null && pageConfig['requireAuth'] == false) {
      return null;
    }
    if (appState.authStatus == AuthStatus.unauthenticated) {
      return "/login";
    }
    if (appState.authStatus == AuthStatus.authenticated &&
        routerState.matchedLocation == "/login") {
      return "/home";
    }
    return null;
  }

  List<GoRoute> get extraRoutes => [];

  void routeInit(BuildContext context, GoRouterState state, Widget child) {}

  Widget wrapperBuilder(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    return child;
  }

  GoRouter get router {
    return appRouter;
  }

  GoRouter get appRouter => GoRouter(
        initialLocation: initialRoute,
        debugLogDiagnostics: true,
        navigatorKey: _rootNavigatorKey,
        routes: [
          ShellRoute(
            builder: (context, state, child) {
              routeInit(context, state, child);
              AppRepository appRepository = context.read<AppRepository>();
              return MiAppWrapper(
                loadingWidget: appRepository.loadingWidget,
                child: context.read<IAuthRepository?>() != null
                    ? MiAuthWrapper(
                        routerState: state,
                        authRedirect: authRedirect,
                        loadingWidget: appRepository.loadingWidget,
                        child: wrapperBuilder(context, state, child),
                      )
                    : wrapperBuilder(context, state, child),
              );
            },
            routes: [
              ...extraRoutes,
              GoRoute(
                name: MiSelectFromListPage.name,
                path: MiSelectFromListPage.path,
                builder: (context, state) => MiSelectFromListPage(
                  pageArgs: state.extra as Map?,
                ),
              ),
              GoRoute(
                name: MiReorderListPage.name,
                path: MiReorderListPage.path,
                builder: (context, state) => MiReorderListPage(
                  pageArgs: state.extra as Map?,
                ),
              ),
              GoRoute(
                name: "route1",
                path: "/:route1",
                builder: (context, state) {
                  Map args = (state.extra as Map?) ?? {};
                  args.addEntries(state.pathParameters.entries);
                  args.addEntries(state.uri.queryParameters.entries);
                  args['route'] = state.matchedLocation;
                  return DefaultPage(
                    key: Key(state.matchedLocation.toString() + state.uri.queryParameters.toString()),
                    pageArgs: args,
                  );
                },
              ),
              GoRoute(
                name: "route2",
                path: "/:route1/:route2",
                builder: (context, state) {
                  Map args = (state.extra as Map?) ?? {};
                  args.addEntries(state.pathParameters.entries);
                  args.addEntries(state.uri.queryParameters.entries);
                  args['route'] = state.matchedLocation;
                  return DefaultPage(
                    key: Key(state.matchedLocation.toString()),
                    pageArgs: args,
                  );
                },
              ),
              GoRoute(
                name: "route3",
                path: "/:route1/:route2/:route3",
                builder: (context, state) {
                  Map args = (state.extra as Map?) ?? {};
                  args.addEntries(state.pathParameters.entries);
                  args.addEntries(state.uri.queryParameters.entries);
                  args['route'] = state.matchedLocation;
                  return DefaultPage(
                    key: Key(state.matchedLocation.toString()),
                    pageArgs: args,
                  );
                },
              ),
              GoRoute(
                name: "route4",
                path: "/:route1/:route2/:route3/:route4",
                builder: (context, state) {
                  Map args = (state.extra as Map?) ?? {};
                  args.addEntries(state.pathParameters.entries);
                  args.addEntries(state.uri.queryParameters.entries);
                  args['route'] = state.matchedLocation;
                  return DefaultPage(
                    key: Key(state.matchedLocation.toString()),
                    pageArgs: args,
                  );
                },
              ),
            ],
          ),
        ],
      );
}
