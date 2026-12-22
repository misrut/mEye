import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/extension/MiExtension.dart';
import 'package:meye/src/core/extension/MiExtensionRegistry.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/MapPageLayout.dart';
import 'package:meye/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiShared/MiLoadingPopup.dart';
import 'package:meye/src/features/chat/ui/ChatPageLayout/ChatPageLayout.dart';
import 'package:meye/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart';
import 'package:meye/src/features/list/ui/ListPageLayout/ListPageLayout.dart';
import 'package:meye/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart';
import 'package:meye/src/features/filter/ui/FilterPageLayout/FilterPageLayout.dart';
import 'package:meye/src/features/popup/ui/MiPopup.dart';
import 'package:meye/src/features/snackbar/ui/MiSnackBar.dart';

import '../../models/PageState.dart';

abstract class PageLayout extends MiStatelessWidget {
  final Param<Color, String> bgColor = const Param('bgColor');

  static const String componentName = 'page';
  static const String typeKey = 'pageLayout';
  @override
  String get getComponentName => componentName;

  const PageLayout({
    super.key,
    required super.componentConfig,
  });

  factory PageLayout.builder(ComponentConfig componentConfig, {Key? key}) {
    return switch (componentConfig.config?[typeKey]) {
      DefaultPageLayout.typeValue =>
        DefaultPageLayout.builder(componentConfig, key: key),
      CardWithBgPageLayout.typeValue =>
        CardWithBgPageLayout.builder(componentConfig, key: key),
      MapPageLayout.typeValue =>
        MapPageLayout.builder(componentConfig, key: key),
      ChatPageLayout.typeValue =>
        ChatPageLayout.builder(componentConfig, key: key),
      ListPageLayout.typeValue =>
        ListPageLayout.builder(componentConfig, key: key),
      NestedListPageLayout.typeValue =>
        NestedListPageLayout.builder(componentConfig, key: key),
      FilterPageLayout.typeValue =>
        FilterPageLayout.builder(componentConfig, key: key),
      _ => _fromExtension(componentConfig),
      // case ChatPageLayoutBuilder.typeValue:
      //   component['component'] = ChatPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // case CardWithBgPageLayoutBuilder.typeValue:
      //   component['component'] = CardWithBgPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // case MapPageLayoutBuilder.typeValue:
      //   component['component'] = MapPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // default:
      //   return const SizedBox.shrink();
    };
  }

  /// Looks up the `pageLayout` typeValue in the installed `MiExtension`s.
  /// Throws the same `Invalid Type` exception when no extension layout
  /// matches, or when the extension factory does not return a `PageLayout`.
  static PageLayout _fromExtension(ComponentConfig componentConfig) {
    final MiPageLayoutFactory? factory =
        MiExtensionRegistry.current.pageLayouts[componentConfig.config?[typeKey]];
    if (factory == null) throw MiException(errorCode: 'Invalid Type');
    return factory(componentConfig);
  }

  @override
  Widget buildWidget(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocConsumer<MiCubit, MiState>(
          bloc: cubit,
          listener: stateListener,
          builder: (context, state) {
            return Stack(
              children: [
                Container(
                  height: constraints.maxHeight,
                  width: constraints.maxWidth,
                  color: resolveParam(bgColor) ?? resolveColor('bgColor'),
                  child: pageStateHandler(
                    context: context,
                    state: state,
                    page: SafeArea(
                      child: Form(
                        key: cubit?.formKey,
                        child: responsiveWrapper(
                          context,
                          responsiveSizedBox(
                            child: buildPageLayout(context, state),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (cubit?.popupRepository != null)
                  StreamBuilder(
                    stream: cubit?.popupRepository?.popupStream,
                    builder: (context, snapshot) {
                      if (snapshot.data == null ||
                          (snapshot.data as Map).isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return SizedBox(
                        height: constraints.maxHeight,
                        width: constraints.maxWidth,
                        child: MiPopup(
                          cubit: cubit!,
                          widgetArgs: snapshot.data?['widgetArgs'],
                          config: snapshot.data?['config'],
                        ),
                      );
                    },
                  ),
                buildLoadingPopup(
                      context: context,
                      state: state,
                    ) ??
                    const SizedBox.shrink(),
                ...buildPopups(
                  context: context,
                  state: state,
                  constraints: constraints,
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Widget> buildPopups({
    required BuildContext context,
    required MiState state,
    required BoxConstraints constraints,
  }) {
    return [];
  }

  void stateListener(BuildContext context, MiState state) {
    if (state.pageState == PageState.silentError) {
      MiSnackBar.showErrorSnackBar(
        cubit: cubit!,
        message: state.stateMessage,
      );
    } else if (state.pageState == PageState.success) {
      // ScaffoldMessenger.of(context).clearSnackBars();
    }
  }

  Widget? buildLoadingPopup({
    required BuildContext context,
    required MiState state,
  }) {
    if (state.pageState == PageState.silentLoading) {
      return MiLoadingPopup(
        cubit: cubit!,
        widgetArgs: null,
      );
    }
    return null;
  }

  Widget pageStateHandler({
    required BuildContext context,
    required MiState state,
    required Widget page,
  }) {
    if (state.pageState == PageState.loading) {
      debugPrint(
          '${DateTime.now().toIso8601String()} Loading, message: PageLayout');
      return Loading(cubit: cubit!, widgetArgs: null);
    }
    if (state.pageState == PageState.error) {
      return const Text('error');
    }
    return page;
  }

  Widget responsiveWrapper(BuildContext context, Widget page) {
    return page;
  }

  List<double> get visualBreakpoints =>
      [600, 720, 840, 960, 1080, 1200, 1400, 1600];

  Alignment get pageAlignment => Alignment.topCenter;

  double getPageBodyWidth(double maxWidth) {
    double pageBodyWidth = maxWidth;
    for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
      double breakpoint = visualBreakpoints[i];
      if (maxWidth > breakpoint) {
        pageBodyWidth = breakpoint;
        break;
      }
    }
    return pageBodyWidth;
  }

  Widget responsiveSizedBox({required Widget child}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double pageBodyWidth = getPageBodyWidth(constraints.maxWidth);
        return Align(
          alignment: pageAlignment,
          child: SizedBox(
            width: pageBodyWidth,
            child: child,
          ),
        );
      },
    );
  }

  Widget buildPageLayout(BuildContext context, MiState state);
}
