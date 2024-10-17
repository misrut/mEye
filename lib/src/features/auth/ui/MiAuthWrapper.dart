import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/uiShared/MiDefaultError.dart';
import 'package:misrut_core/src/core/uiShared/MiWrapper.dart';
import 'package:misrut_core/src/core/uiShared/MiDefaultLoading.dart';

class MiAuthWrapper extends StatefulWidget {
  final GoRouterState routerState;
  final Widget child;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  final String? Function(
    BuildContext context,
    AppState appState,
    GoRouterState routerState,
    Map? pageConfig,
  )? authRedirect;

  const MiAuthWrapper({
    super.key,
    required this.child,
    this.loadingWidget,
    this.errorWidget,
    this.authRedirect,
    required this.routerState,
  });

  @override
  State<MiAuthWrapper> createState() => _MiAuthWrapperState();
}

class _MiAuthWrapperState extends State<MiAuthWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.authRedirect != null) {
        String? redirectRoute = widget.authRedirect!(
            context, context.read<AppBloc>().state, widget.routerState, null);
        if (redirectRoute != null) {
          GoRouter.of(context).replace(redirectRoute);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppBloc, AppState>(
      listener: (context, state) {
        if (widget.authRedirect != null) {
          String? redirectRoute =
              widget.authRedirect!(context, state, widget.routerState, null);
          if (redirectRoute != null) {
            GoRouter.of(context).replace(redirectRoute);
          }
        }
      },
      buildWhen: (previous, current) =>
          previous.authStatus != current.authStatus,
      builder: (context, state) {
        String? redirectRoute;
        if (widget.authRedirect != null) {
          redirectRoute =
              widget.authRedirect!(context, state, widget.routerState, null);
        }
        if (state.authStatus == AuthStatus.uninitialized) {
          return widget.loadingWidget ??
              MiDefaultLoading.defaultLoadingWidget();
        } else if (state.authStatus == AuthStatus.error) {
          return widget.errorWidget ??
              MiDefaultError.defaultErrorWidget(context);
        } else if (state.authStatus == AuthStatus.unauthenticated ||
            state.authStatus == AuthStatus.authenticated) {
          if (redirectRoute != null &&
              redirectRoute != widget.routerState.matchedLocation) {
            return widget.loadingWidget ??
                MiDefaultLoading.defaultLoadingWidget();
          }
          return widget.child;
        }
        return widget.loadingWidget ?? MiDefaultLoading.defaultLoadingWidget();
      },
    );
  }
}

class OldMiAuthWrapper extends MiWrapper {
  final GoRouterState routerState;

  final String? Function(
    BuildContext context,
    AppState appState,
    GoRouterState routerState,
    Map? pageConfig,
  )? authRedirect;

  const OldMiAuthWrapper({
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
