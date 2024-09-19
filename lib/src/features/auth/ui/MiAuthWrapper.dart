import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/uiShared/MiWrapper.dart';

class MiAuthWrapper extends MiWrapper {
  final GoRouterState routerState;

  final String? Function(
    BuildContext context,
    AppState appState,
    GoRouterState routerState,
    Map? pageConfig,
  )? authRedirect;

  const MiAuthWrapper({
    super.key,
    required super.child,
    super.loadingWidget,
    super.errorWidget,
    required this.routerState,
    this.authRedirect,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppBloc, AppState>(
      listener: (context, state) {
        if (authRedirect != null) {
          String? redirectRoute =
              authRedirect!(context, state, routerState, null);
          if (redirectRoute != null) {
            GoRouter.of(context).replace(redirectRoute);
          }
        }
      },
      buildWhen: (previous, current) =>
          previous.authStatus != current.authStatus,
      builder: (context, state) {
        String? redirectRoute;
        if (authRedirect != null) {
          redirectRoute = authRedirect!(context, state, routerState, null);
        }
        if (state.authStatus == AuthStatus.uninitialized) {
          return loadingWidget ?? defaultLoadingWidget();
        } else if (state.authStatus == AuthStatus.error) {
          return errorWidget ?? defaultErrorWidget(context);
        } else if (state.authStatus == AuthStatus.unauthenticated ||
            state.authStatus == AuthStatus.authenticated) {
          if (redirectRoute != null &&
              redirectRoute != routerState.matchedLocation) {
            return loadingWidget ?? defaultLoadingWidget();
          }
          return child;
        }
        return loadingWidget ?? defaultLoadingWidget();
      },
    );
  }
}
