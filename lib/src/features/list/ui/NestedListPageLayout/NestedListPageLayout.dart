import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/IconDataHelper.dart';
import 'package:meye/src/core/helpers/FontWeight.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:meye/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/drawer/DrawerRepository.dart';
import 'package:shimmer/shimmer.dart';

class NestedListPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<double, num> headerHeight =
      const Param('headerHeight', helper: DoubleHelper.get);
  final Param<List, List> body = const Param('body');
  final Param<double, num> bodySpacing =
      const Param('bodySpacing', helper: DoubleHelper.get);
  final Param<Widget, Map> footer = const Param('footer', requiresBuild: true);
  final Param<bool, bool> canRefresh = const Param('canRefresh');
  final Param<String, String> layoutConfig = const Param('layoutConfig');
  final Param<String, String> bodyLayoutConfig = const Param('bodyLayoutConfig');
  final Param<List, List> buttons = const Param('buttons', requiresBuild: true);
  final Param<dynamic, dynamic> floatingActionButton =
      const Param('floatingActionButton');
  final Param<String, String> popRoute = const Param('popRoute');
  final Param<Widget, Map> bottomBar =
      const Param('bottomBar', requiresBuild: true);
  final Param<List, String> listKey = const Param('listKey');
  final Param<List, String> innerListKey = const Param('innerListKey');
  final Param<String, String> groupTitle = const Param('groupTitle');
  final Param<double, num> groupTitleSize = const Param('groupTitleSize');
  final Param<FontWeight, int> groupTitleWeight =
      const Param('groupTitleWeight', helper: FontWeightHelper.get);
  final Param<String, String> groupTitleColor = const Param('groupTitleColor');
  final Param<String, String> groupTitleStyle = const Param('groupTitleStyle');
  final Param<String, String> groupTitleCasing =
      const Param('groupTitleCasing');
  final Param<List, List> groupButtons = const Param('groupButtons');
  final Param<Map, Map> card = const Param('card');
  final Param<double, num> spacing = const Param('spacing');
  final Param<double, num> innerSpacing = const Param('innerSpacing');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<Widget, Map> emptyDisplayComponent =
      const Param('emptyDisplayComponent', requiresBuild: true);

  static const String componentName = 'nestedListPageLayout';
  static const String typeValue = 'nestedList';
  @override
  String get getComponentName => componentName;

  const NestedListPageLayout({
    super.key,
    required super.componentConfig,
  });

  const NestedListPageLayout.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  NestedListPageLayout.internal({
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
    double? headerHeight,
    List<Widget>? body,
    double? bodySpacing,
    Widget? footer,
    bool? canRefresh,
    String? layoutConfig,
    List<Widget>? buttons,
    Map? floatingActionButton,
    String? popRoute,
    String? listKey,
    String? innerListKey,
    String? groupTitle,
    num? groupTitleSize,
    FontWeight? groupTitleWeight,
    String? groupTitleColor,
    dynamic groupTitleStyle,
    String? groupTitleCasing,
    Map? card,
    num? spacing,
    num? innerSpacing,
    bool? searchable,
    Widget? emptyDisplayComponent,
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
              "listKey": listKey,
              "innerListKey": innerListKey,
              "groupTitle": groupTitle,
              "groupTitleSize": groupTitleSize,
              "groupTitleWeight": groupTitleWeight,
              "groupTitleColor": groupTitleColor,
              "groupTitleStyle": groupTitleStyle,
              "groupTitleCasing": groupTitleCasing,
              "card": card,
              "spacing": spacing,
              "innerSpacing": innerSpacing,
              "searchable": searchable,
              "emptyDisplayComponent": emptyDisplayComponent,
              "headerHeight": headerHeight,
            },
          ),
        );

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
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _FixedHeightHeaderDelegate(
                    child: headerWidget,
                    padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                    height: resolvedHeaderHeight,
                    bgColor: resolveParam(bgColor) ?? resolveColor('bgColor'),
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
                          "layoutConfig": resolveParam(bodyLayoutConfig) ?? '3-1',
                        },
                      ),
                    ),
                  ),
                ),

              // LOGIC: If loading, show Shimmer Slivers. If loaded, show Data Slivers.
              if (state.pageState == PageState.loading)
                ..._buildShimmerList()
              else if (listData.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: emptyDisplayComponent ?? const Text("No items"),
                  ),
                )
              else
                for (int i = 0; i < listData.length; i++)
                  ..._buildGroup(
                      context: context,
                      constraints: constraints,
                      layout: layout,
                      widgetArgs: widgetArgs ?? {},
                      listData: listData,
                      index: i),

              SliverToBoxAdapter(child: SizedBox(height: bottomPadding)),
            ],
          ),
        );
      },
    );
  }

  double get bottomPadding => 40;

  List<Widget> _buildGroup({
    required BuildContext context,
    required BoxConstraints constraints,
    required LayoutType layout,
    required Map widgetArgs,
    required List listData,
    required int index,
  }) {
    if (kDebugMode) {
      debugPrint(
          '${DateTime.now().toIso8601String()} Building Group, index: $index');
    }
    final Map newWidgetArgs = DataUtil.updateWidgetArgs(
        widgetArgs, [getRawValue(listKey)!, '\${[$index]}']);
    if (resolveParam(searchable) == true &&
        listData[index]?['match'] == false) {
      return [];
    }
    return [
      _buildSectionHeader(
        context: context,
        widgetArgs: newWidgetArgs,
        index: index,
      ),
      _buildInnerList(
        context: context,
        widgetArgs: newWidgetArgs,
        listData: listData,
        outerListIndex: index,
        constraints: constraints,
        layout: layout,
      ),
    ];
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required Map widgetArgs,
    required int index,
  }) {
    if (kDebugMode) {
      debugPrint(
          '${DateTime.now().toIso8601String()} Building Section Header for index: $index');
    }
    final String? resolvedTitle =
        resolveParam(groupTitle, widgetArgs: widgetArgs);
    final bool hasTitle =
        resolvedTitle != null && resolvedTitle.trim().isNotEmpty;
    final bool hasGroupButtons = resolveParam(groupButtons) != null;

    if (!hasTitle && !hasGroupButtons) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 4, 28, 12),
        child: Row(
          children: [
            Expanded(
              child: MiText(
                componentConfig: componentConfig.copyWith(
                  config: {
                    'text': resolvedTitle ?? '',
                    'size': resolveParam(groupTitleSize),
                    'weight': resolveParam(groupTitleWeight),
                    'color': resolveParam(groupTitleColor),
                    'style': resolveParam(groupTitleStyle),
                    'casing': resolveParam(groupTitleCasing),
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (hasGroupButtons)
              MiRow.internal(
                cubit: componentConfig.cubit,
                widgetArgs: widgetArgs,
                children: resolveParam(groupButtons, widgetArgs: widgetArgs),
                spacing: 12,
                runSpacing: 2,
                mainAxisAlignment: 'end',
                runAxisAlignment: 'end',
              )
          ],
        ),
      ),
    );
  }

  Widget _buildInnerList({
    required BuildContext context,
    required Map widgetArgs,
    required List listData,
    required int outerListIndex,
    required BoxConstraints constraints,
    required LayoutType layout,
  }) {
    String innerListKey =
        DataUtil.extractKey(key: getRawValue(this.innerListKey)!);
    List innerList = listData[outerListIndex][innerListKey] ?? [];
    final resolvedLayoutConfig = resolveParam(layoutConfig) ?? '3-1';
    final int crossAxisCount = ResponsiveBuilder.getCrossAxisCount(
            resolvedLayoutConfig, layout)[layout] ??
        1;
    if (crossAxisCount > 1) {
      final int rowCount = (innerList.length / crossAxisCount).ceil();
      return SliverList(
        key: Key(
            'sliver_${outerListIndex}_${identityHashCode(listData[outerListIndex])}'),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            debugPrint(
                'outerListIndex: $outerListIndex innerListIndex: $index');
            final int startIndex = index * crossAxisCount;
            final int endIndex =
                (startIndex + crossAxisCount < innerList.length)
                    ? startIndex + crossAxisCount
                    : innerList.length;

            final List<dynamic> rowInnerList =
                innerList.sublist(startIndex, endIndex);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < rowInnerList.length; i++)
                    Builder(
                      builder: (context) {
                        final int innerListIndex = index * crossAxisCount + i;
                        final Map newWidgetArgs = DataUtil.updateWidgetArgs(
                            widgetArgs, [
                          getRawValue(this.innerListKey)!,
                          '\${[$innerListIndex]}'
                        ]);
                        if (resolveParam(searchable) == true &&
                            innerList[innerListIndex]?['match'] == false) {
                          return const SizedBox.shrink();
                        }
                        final int outerIdentity =
                            identityHashCode(listData[outerListIndex]);
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                // Remove trailing padding on the last item in this row.
                                right: i == rowInnerList.length - 1 ? 0 : 20),
                            child: KeyedSubtree(
                              key: ValueKey(
                                  'nested_${outerIdentity}_${outerListIndex}_$innerListIndex'),
                              child: buildComponent(
                                resolveParam(card, widgetArgs: newWidgetArgs) ??
                                    {},
                                newWidgetArgs,
                              ) ??
                                  SizedBox.shrink(),
                            ),
                          ),
                        );
                      },
                    ),
                  // Fill empty spots in the last row so items align left
                  for (int i = 0; i < crossAxisCount - rowInnerList.length; i++)
                    const Expanded(child: SizedBox()),
                ],
              ),
            );
          },
          childCount: rowCount,
        ),
      );
    }
    return SliverList(
      key: Key(
          'sliver_${outerListIndex}_${identityHashCode(listData[outerListIndex])}'),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (kDebugMode) {
            debugPrint(
                'NestedListPageLayout indices: outer=$outerListIndex inner=$index');
          }
          if (resolveParam(searchable) == true &&
              innerList[index]?['match'] == false) {
            return const SizedBox.shrink();
          }
          final Map newWidgetArgs = DataUtil.updateWidgetArgs(
              widgetArgs, [getRawValue(this.innerListKey)!, '\${[$index]}']);
          final int outerIdentity =
              identityHashCode(listData[outerListIndex]);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: KeyedSubtree(
              key: ValueKey(
                  'nested_${outerIdentity}_${outerListIndex}_$index'),
              child: buildComponent(
                    resolveParam(card, widgetArgs: newWidgetArgs) ?? {},
                    newWidgetArgs,
                  ) ??
                  const SizedBox.shrink(),
            ),
          );
        },
        childCount: innerList.length,
      ),
    );
  }

  // --- SHIMMER BUILDERS ---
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

  // This generates fake slivers to mimic the final structure
  List<Widget> _buildShimmerList() {
    if (kDebugMode) {
      debugPrint(
          '${DateTime.now().toIso8601String()} Loading: Shimmer NestedListPageLayout');
    }
    return [
      // Fake Group 1 Header
      SliverToBoxAdapter(child: _buildShimmerListHeader()),
      // Fake Group 1 Items (3 items)
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildShimmerInnerListCard(),
          childCount: 3,
        ),
      ),
      // Fake Group 2 Header
      SliverToBoxAdapter(child: _buildShimmerListHeader()),
      // Fake Group 2 Items (2 items)
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildShimmerInnerListCard(),
          childCount: 2,
        ),
      ),
    ];
  }

  Widget _buildShimmerListHeader() {
    return Container(
      alignment: Alignment.centerLeft,
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 40,
          width: 150,
          margin: const EdgeInsets.fromLTRB(28, 4, 28, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerInnerListCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: 180, // Approximate height of the real card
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

  Widget getPage() {
    return Column(
      children: [
        resolveParam(header) ?? const SizedBox.shrink(),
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
  }
}

class _FixedHeightHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _FixedHeightHeaderDelegate({
    required this.child,
    required this.padding,
    required this.height,
    this.bgColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double height;
  final Color? bgColor;

  double get _totalExtent => height + padding.vertical;

  @override
  double get maxExtent => _totalExtent;

  @override
  double get minExtent => _totalExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: shrinkOffset > 0
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      padding: padding,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _FixedHeightHeaderDelegate oldDelegate) {
    return child != oldDelegate.child ||
        padding != oldDelegate.padding ||
        height != oldDelegate.height;
  }
}
