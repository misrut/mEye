import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/repositories/AppRepository.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/features/notification/MiNotification.dart';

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
    return getChild();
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
    return BlocBuilder<T, E>(
      builder: (context, state) {
        return Scaffold(
          body: state.ui ?? const SizedBox.shrink(),
        );
      },
    );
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
    ThemeRepository theme = context.read<ThemeRepository>();
    Widget? loadingWidget = context.read<AppRepository>().pageLoadingWidget;
    return loadingWidget ?? SizedBox(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      child: Center(
        child: SpinKitCircle(
          size: size ?? 120,
          color: theme.get('primary'),
        ),
      ),
    );
  }
}
