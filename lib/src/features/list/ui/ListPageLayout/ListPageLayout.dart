import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/IconDataHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:meye/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/drawer/DrawerRepository.dart';
import 'package:shimmer/shimmer.dart';

/// Single-list page layout (no groups / no nested list).
/// Use [listKey] for the list data and [card] for each item template.
class ListPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<double, num> headerHeight =
      const Param('headerHeight', helper: DoubleHelper.get);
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
  final Param<List, String> listKey = const Param('listKey');
  final Param<Map, Map> card = const Param('card');
  final Param<double, num> spacing = const Param('spacing');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<Widget, Map> emptyDisplayComponent =
      const Param('emptyDisplayComponent', requiresBuild: true);
  final Param<String, String> emptyDisplayText =
      const Param('emptyDisplayText');

  static const String componentName = 'listPageLayout';
  static const String typeValue = 'list';

  @override
  String get getComponentName => componentName;

  const ListPageLayout({
    super.key,
    required super.componentConfig,
  });

  const ListPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  double getPageBodyWidth(double maxWidth) => maxWidth;

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    return page;
  }

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop && resolveParam(popRoute) != null) {
          GoRouter.of(context).go(resolveParam(popRoute)!);
        }
      },
      child: scaffoldWrapper(
        context: context,
        body: buildBodyContent(context: context, state: state),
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

    final DrawerRepository drawerRepository = context.read<DrawerRepository>();

    return ResponsiveBuilder(
      builder: (context, constraints, layout) {
        final bool permanent = DrawerRepository.usePermanentSidebarIn(context);
        final Widget? nav =
            drawerRepository.getDrawer(cubit!, permanent: permanent);

        final Widget? bottomBar = _buildBottomBar();
        final Widget? fabColumn = floatingActionButtons == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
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
              );

        final Widget bodyWithBottomBar =
            (permanent && nav != null && (bottomBar != null || fabColumn != null))
                ? Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            body,
                            if (fabColumn != null)
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: fabColumn,
                              ),
                          ],
                        ),
                      ),
                      if (bottomBar != null) bottomBar,
                    ],
                  )
                : body;

        return Scaffold(
          key: Key(resolve(this.body).hashCode.toString()),
          backgroundColor: resolveParam(bgColor) ?? resolveColor('bgColor'),
          drawer: permanent ? null : nav,
          floatingActionButton: permanent ? null : fabColumn,
          body: permanent && nav != null
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nav,
                    Expanded(child: bodyWithBottomBar),
                  ],
                )
              : bodyWithBottomBar,
          bottomNavigationBar: permanent ? null : bottomBar,
        );
      },
    );
  }

  @override
  Widget pageStateHandler({
    required BuildContext context,
    required MiState state,
    required Widget page,
  }) {
    return page;
  }

  Widget buildBodyContent({
    required BuildContext context,
    required MiState state,
  }) {
    List listData = resolveParam(listKey) ?? [];
    Widget? emptyDisplayComponent = resolveParam(this.emptyDisplayComponent);
    final String? emptyDisplayText = resolveParam(this.emptyDisplayText);
    if (emptyDisplayComponent == null && emptyDisplayText != null) {
      emptyDisplayComponent = Text(emptyDisplayText);
    }
    return ResponsiveBuilder(
      builder: (context, constraints, layout) {
        cubit?.updateContext(context: context);
        final Widget? headerWidget = resolveParam(header);
        final double resolvedHeaderHeight = resolveParam(headerHeight) ?? 54;
        return RefreshIndicator(
          onRefresh: () async {
            cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
          },
          color: resolveColor('primary'),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (state.pageState == PageState.loading)
                _buildShimmerHeader()
              else if (headerWidget != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                    child: SizedBox(
                      height: resolvedHeaderHeight,
                      child: headerWidget,
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SizedBox(height: 8),
              ),
              if (state.pageState == PageState.loading)
                _buildShimmerBody()
              else if (resolveParam(body) != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: MiColumn.builder(
                      componentConfig.copyWith(
                        config: {
                          "children": resolveParam(body),
                          "spacing": resolveParam(bodySpacing) ?? 20,
                          "layoutConfig": resolveParam(layoutConfig) ?? '3-1',
                        },
                      ),
                    ),
                  ),
                ),
              if (state.pageState == PageState.loading)
                ..._buildShimmerList()
              else if (listData.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: emptyDisplayComponent ?? const Text("No items"),
                  ),
                )
              else
                ..._buildSingleList(
                  context: context,
                  constraints: constraints,
                  layout: layout,
                  listData: listData,
                ),
              SliverToBoxAdapter(child: SizedBox(height: bottomPadding)),
            ],
          ),
        );
      },
    );
  }

  double get bottomPadding => 40;

  List<Widget> _buildSingleList({
    required BuildContext context,
    required BoxConstraints constraints,
    required LayoutType layout,
    required List listData,
  }) {
    final String? rawListKey = getRawValue(listKey);
    if (rawListKey == null) return [];

    final resolvedLayoutConfig = resolveParam(layoutConfig) ?? '3-1';
    final int crossAxisCount = ResponsiveBuilder.getCrossAxisCount(
            resolvedLayoutConfig, layout)[layout] ??
        1;

    if (crossAxisCount > 1) {
      final int rowCount = (listData.length / crossAxisCount).ceil();
      return [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final int startIndex = index * crossAxisCount;
              final int endIndex =
                  (startIndex + crossAxisCount < listData.length)
                      ? startIndex + crossAxisCount
                      : listData.length;
              final List<dynamic> rowList =
                  listData.sublist(startIndex, endIndex);
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < rowList.length; i++)
                      Builder(
                        builder: (context) {
                          final int itemIndex = index * crossAxisCount + i;
                          if (resolveParam(searchable) == true &&
                              listData[itemIndex]?['match'] == false) {
                            return const SizedBox.shrink();
                          }
                          final Map newWidgetArgs = DataUtil.updateWidgetArgs(
                              widgetArgs ?? {},
                              [rawListKey, '\${[$itemIndex]}']);
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                  right: i < rowList.length - 1 ? 20 : 0),
                              child: buildComponent(
                                    resolveParam(card,
                                            widgetArgs: newWidgetArgs) ??
                                        {},
                                    newWidgetArgs,
                                  ) ??
                                  SizedBox.shrink(),
                            ),
                          );
                        },
                      ),
                    for (int i = 0; i < crossAxisCount - rowList.length; i++)
                      const Expanded(child: SizedBox()),
                  ],
                ),
              );
            },
            childCount: rowCount,
          ),
        ),
      ];
    }

    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (resolveParam(searchable) == true &&
                listData[index]?['match'] == false) {
              return const SizedBox.shrink();
            }
            final Map newWidgetArgs = DataUtil.updateWidgetArgs(
                widgetArgs ?? {}, [rawListKey, '\${[$index]}']);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: buildComponent(
                resolveParam(card, widgetArgs: newWidgetArgs) ?? {},
                newWidgetArgs,
              ),
            );
          },
          childCount: listData.length,
        ),
      ),
    ];
  }

  Widget _buildShimmerHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Row(
          children: [
            Container(
              alignment: Alignment.centerLeft,
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Container(
              alignment: Alignment.centerLeft,
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: 40,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerBody() {
    return SliverToBoxAdapter(
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 48,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildShimmerList() {
    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildShimmerCard(),
          childCount: 5,
        ),
      ),
    ];
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: 80,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget? _buildBottomBar() {
    if (resolveParam(bottomBar) == null) return null;
    return resolveParam(bottomBar);
  }
}
