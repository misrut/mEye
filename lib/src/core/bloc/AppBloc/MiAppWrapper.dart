import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/uiShared/MiDefaultError.dart';
import 'package:misrut_core/src/core/uiShared/MiDefaultLoading.dart';
import 'package:misrut_core/src/core/uiShared/MiWrapper.dart';

class MiAppWrapper extends StatelessWidget {
  final Widget child;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const MiAppWrapper({
    super.key,
    required this.child,
    this.loadingWidget,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) => previous.appStatus != current.appStatus,
      builder: (context, state) {
        if (state.appStatus == AppStatus.uninitialized) {
          return loadingWidget ?? MiDefaultLoading.defaultLoadingWidget();
        } else if (state.appStatus == AppStatus.error) {
          return errorWidget ?? MiDefaultError.defaultErrorWidget(context);
        } else if (state.appStatus == AppStatus.working) {
          return child;
        }
        return Container();
      },
    );
  }
}

class OldMiAppWrapper extends MiWrapper {
  const OldMiAppWrapper({
    super.key,
    required super.child,
    super.loadingWidget,
    super.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) => previous.appStatus != current.appStatus,
      builder: (context, state) {
        if (state.appStatus == AppStatus.uninitialized) {
          return loadingWidget ?? defaultLoadingWidget();
        } else if (state.appStatus == AppStatus.error) {
          return errorWidget ?? defaultErrorWidget(context);
        } else if (state.appStatus == AppStatus.working) {
          return child;
        }
        return Container();
      },
    );
  }
}
