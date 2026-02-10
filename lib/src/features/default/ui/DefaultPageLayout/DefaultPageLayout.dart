import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class DefaultPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<List, List> body = const Param('body');
  final Param<double, num> bodySpacing =
      const Param('bodySpacing', helper: DoubleHelper.get);
  final Param<Widget, Map> footer = const Param('footer', requiresBuild: true);
  final Param<bool, bool> canRefresh = const Param('canRefresh');
  final Param<String, String> layoutConfig = const Param('layoutConfig');
  final Param<List, List> buttons = const Param('buttons', requiresBuild: true);
  final Param<dynamic, dynamic> floatingActionButton =
      const Param('floatingActionButton');
  final Param<String, String> popRoute = const Param('popRoute');
  final Param<Widget, Map> bottomBar =
      const Param('bottomBar', requiresBuild: true);

  static const String componentName = 'defaultPageLayout';
  static const String typeValue = 'default';
  @override
  String get getComponentName => componentName;

  const DefaultPageLayout({
    super.key,
    required super.componentConfig,
  });

  const DefaultPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);
  DefaultPageLayout.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? bgColor,
    Widget? header,
    List<Widget>? body,
    double? bodySpacing,
    Widget? footer,
    bool? canRefresh,
    String? layoutConfig,
    List<Widget>? buttons,
    dynamic floatingActionButton,
    String? popRoute,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              "color": color,
              "width": width,
              "height": height,
              "padding": padding,
              "margin": margin,
              "alignment": alignment,
              "bgColor": bgColor,
              "header": header,
              "body": body,
              "bodySpacing": bodySpacing,
              "footer": footer,
              "canRefresh": canRefresh,
              "layoutConfig": layoutConfig,
              "buttons": buttons,
              "floatingActionButton": floatingActionButton,
              "popRoute": popRoute,
            },
          ),
        );

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    if (kIsWeb) {
      return scaffoldWrapper(
        context: context,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: page,
        ),
      );
    }
    return page;
  }

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    // Return early for web, since responsiveWrapper handles its scaffold
    if (kIsWeb) {
      return getPage();
    }

    // For mobile, determine the body widget based on canRefresh
    final Widget bodyContent;
    if (resolveParam(canRefresh) ?? false) {
      bodyContent = LiquidPullToRefresh(
        onRefresh: () async {
          cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
        },
        color: resolveColor('accent'),
        backgroundColor: resolveColor('white'),
        showChildOpacityTransition: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          child: getPage(),
        ),
      );
    } else {
      bodyContent = SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: getPage(),
      );
    }

    // Now, wrap the determined body in the Scaffold for ALL mobile cases
    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop && resolveParam(popRoute) != null) {
          GoRouter.of(context).go(resolveParam(popRoute)!);
        }
      },
      child: scaffoldWrapper(
        context: context,
        body: bodyContent,
      ),
    );
  }

  Widget scaffoldWrapper({
    required BuildContext context,
    required Widget body,
  }) {
    dynamic floatingActionButtons = resolveParam(floatingActionButton);

    List floatingActionButtonList = [];
    if (floatingActionButtons is Map) {
      floatingActionButtonList.add(floatingActionButtons);
    } else if (floatingActionButtons is List) {
      floatingActionButtonList = floatingActionButtons;
    }

    final DrawerRepository? drawerRepository =
        context.read<DrawerRepository?>();
    final Widget? drawer = drawerRepository?.getDrawer(cubit!);
    return Scaffold(
      key: Key(resolve(this.body).hashCode.toString()),
      backgroundColor: resolveParam(bgColor) ?? resolveColor('bgColor'),
      drawer: drawer,
      floatingActionButton: floatingActionButtons == null
          ? null
          : Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (var floatingActionButton in floatingActionButtonList)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Builder(builder: (context) {
                      dynamic floatingActionButtonAction =
                          resolve(floatingActionButton?['actionName']);
                      return FloatingActionButton(
                        heroTag: UniqueKey(),
                        onPressed: floatingActionButtonAction == null
                            ? null
                            : () {
                                cubit?.invokeAction(
                                    action: floatingActionButtonAction,
                                    widgetArgs: widgetArgs);
                              },
                        backgroundColor: resolveColor(
                            resolve(floatingActionButton['color']) ??
                                'primary'),
                        shape: const CircleBorder(),
                        child: Icon(
                          IconDataHelper.get(
                              resolve(floatingActionButton['icon'])),
                          size: resolve(floatingActionButton['size']) ?? 28,
                          color: resolveColor(
                              floatingActionButton['onSurfaceColor'] ??
                                  'onPrimary'),
                        ),
                      );
                    }),
                  ),
              ],
            ),
      body: body,
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget? _buildBottomBar() {
    if (resolveParam(bottomBar) == null) return null;
    return resolveParam(bottomBar);
  }

  Widget getPage() {
    return Builder(builder: (context) {
      cubit?.updateContext(context: context);
      return Column(
        children: [
          if (resolveParam(header) != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
              child: resolveParam(header)!,
            ),
          const SizedBox(height: 8),
          if (resolveParam(body) != null)
            Padding(
              padding: resolveParam(padding) ??
                  const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MiColumn.builder(componentConfig.copyWith(
                    config: {
                      "children": resolveParam(body),
                      "spacing": resolveParam(bodySpacing) ?? 20,
                      "layoutConfig": resolveParam(layoutConfig) ?? '3-1',
                    },
                  )),
                  SizedBox(height: resolveParam(bodySpacing) ?? 20),
                  Column(
                    children: (resolveParam(buttons))?.cast<Widget>() ?? [],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
        ],
      );
    });
  }
}
