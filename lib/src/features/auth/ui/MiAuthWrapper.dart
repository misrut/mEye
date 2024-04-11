import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/uiShared/MiWrapper.dart';

class MiAuthWrapper extends MiWrapper {
  final Widget loginPage;

  const MiAuthWrapper({
    super.key,
    required this.loginPage,
    required super.child,
    super.loadingWidget,
    super.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) =>
          previous.authStatus != current.authStatus,
      builder: (context, state) {
        if (state.authStatus == AuthStatus.uninitialized) {
          return loadingWidget ?? defaultLoadingWidget();
        } else if (state.authStatus == AuthStatus.error) {
          return errorWidget ?? defaultErrorWidget(context);
        } else if (state.authStatus == AuthStatus.unauthenticated) {
          return loginPage;
        } else if (state.authStatus == AuthStatus.authenticated) {
          return child;
        }
        return Container();
      },
    );
  }
}
