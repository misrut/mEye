import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiShared/MiLoadingPopup.dart';
import 'package:misrut_core/src/features/drawer/DrawerRepository.dart';
import 'package:misrut_core/src/features/notification/MiNotification.dart';
import 'package:misrut_core/src/features/popup/ui/MiPopup.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

class MiPage<T extends MiCubit<E>, E extends MiState> extends StatelessWidget {
  final T cubit;
  final Map? pageArgs;

  const MiPage({
    super.key,
    required this.cubit,
    required this.pageArgs,
  });

  @override
  Widget build(BuildContext context) {
    bool showDrawer = pageArgs?['uiConfig']?['showDrawer'] ?? true;
    Widget? drawer;
    if (showDrawer) {
      drawer = context.read<DrawerRepository?>()?.getDrawer(cubit);
    }
    return Scaffold(
      backgroundColor: context.read<ThemeRepository>().get('bgColor'),
      drawer: drawer,
      body: getChild(),
    );
  }

  Widget getChild() {
    return BlocProvider<T>.value(
      value: cubit,
      child: MiPageView(
        pageArgs: pageArgs,
        cubit: cubit,
      ),
    );
  }
}

class MiPageView<T extends MiCubit<E>, E extends MiState>
    extends StatefulWidget {
  const MiPageView({
    super.key,
    required this.pageArgs,
    required this.cubit,
  });

  final Map? pageArgs;
  final T cubit;

  @override
  State<MiPageView> createState() => _MiPageViewState<T, E>();
}

class _MiPageViewState<T extends MiCubit<E>, E extends MiState>
    extends State<MiPageView> {
  StreamSubscription<MiNotification>? notificationSubscription;

  @override
  void initState() {
    super.initState();
    widget.cubit
      ..updateContext(context: context)
      ..getPageDataFromAPI(pageArgs: widget.pageArgs);
    if (widget.cubit.notificationRepository != null) {
      notificationSubscription =
          widget.cubit.notificationRepository?.stream.listen((event) {
        if (event.metaData?['ROUTE'] != null) {
          if (mounted) {
            GoRouter.of(context).push(event.metaData?['ROUTE']);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    notificationSubscription?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocConsumer<T, E>(
          listener: stateListener,
          builder: (context, state) {
            return Stack(
              children: [
                SizedBox(
                  height: constraints.maxHeight,
                  width: constraints.maxWidth,
                  child: pageBuilder(context, state),
                ),
                if (widget.cubit.popupRepository != null)
                  StreamBuilder(
                    stream: widget.cubit.popupRepository?.popupStream,
                    builder: (context, snapshot) {
                      if (snapshot.data == null ||
                          (snapshot.data as Map).isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return SizedBox(
                        height: constraints.maxHeight,
                        width: constraints.maxWidth,
                        child: MiPopup(
                          cubit: widget.cubit,
                          widgetArgs: snapshot.data?['widgetArgs'],
                          config: snapshot.data?['config'],
                        ),
                      );
                    },
                  ),
                if (state.pageState == PageState.silentLoading)
                  MiLoadingPopup(
                    cubit: widget.cubit,
                    widgetArgs: null,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  void stateListener(BuildContext context, E state) {
    if (state.pageState == PageState.silentError) {
      MiSnackBar.showErrorSnackBar(
        cubit: widget.cubit,
        message: state.stateMessage,
      );
    } else if (state.pageState == PageState.success) {
      ScaffoldMessenger.of(context).clearSnackBars();
    }
  }

  Widget pageBuilder(BuildContext context, E state) {
    if (state.pageState == PageState.loading) {
      return Loading(cubit: widget.cubit, widgetArgs: null);
    }
    if (state.pageState == PageState.error) {
      return const Text('error');
    }
    return state.ui ?? const SizedBox.shrink();
  }
}

class Loading extends MiStatelessWidgetDeprecated {
  final double? size;

  const Loading({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.size,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      child: Center(
        child: SpinKitCircle(
          size: size ?? 120,
          color: resolveColor('primary'),
        ),
      ),
    );
  }
}
