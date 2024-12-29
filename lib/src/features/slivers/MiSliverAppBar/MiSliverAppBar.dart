import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/theme/theme.dart';
import 'package:sliver_app_bar_builder/sliver_app_bar_builder.dart';

class MiSliverAppBar extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, dynamic>? title;
  final ParamDeprecated<String, String>? onTapAction;
  final ParamDeprecated<String, String>? backButtonRoute;
  final ParamDeprecated<List, List>? trailingButtons;
  final ParamDeprecated<Widget, Map>? pinnedComponent;
  final ParamDeprecated<Widget, Map>? expandedComponent;
  final ParamDeprecated<List, List>? tabBarButtons;

  const MiSliverAppBar({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.title,
    required this.onTapAction,
    required this.backButtonRoute,
    required this.trailingButtons,
    required this.pinnedComponent,
    required this.expandedComponent,
    required this.tabBarButtons,
  });

  @override
  Widget build(BuildContext context) {
    // var resolvedTitle = resolveParam(title);
    var resolvedBackButtonRoute = resolveParam(backButtonRoute);
    var resolvedTrailingButtons = resolveParam(trailingButtons);
    if (resolvedTrailingButtons is List) {
      resolvedTrailingButtons = resolvedTrailingButtons.cast<Widget>();
    } else {
      resolvedTrailingButtons = [];
    }
    bool canPop = GoRouter.of(context).canPop();
    var resolvedTabBarButtons = resolveParam(tabBarButtons) ?? [];
    Widget? resolvedTitle;
    Map? titleConfig = IMiWidgetBuilder.applyDefault(
      item: resolveParam(title),
      componentName: MiText.componentName,
      defaults: {
        'size': 24,
        'weight': 600,
        'color': "onSurface",
      },
    );
    if (titleConfig != null) {
      resolvedTitle = cubit?.miFactory.build(titleConfig, cubit!, widgetArgs);
    }
    return SliverAppBarBuilder(
      barHeight: 60,
      initialContentHeight: 70,
      initialBarHeight: 0,
      backgroundColorAll: Colors.transparent,
      floating: true,
      pinned: true,
      leadingActions: const [],
      contentPadding: EdgeInsets.zero,
      contentBuilder: (BuildContext context,
          double expandRatio,
          double contentHeight,
          EdgeInsets centerPadding,
          bool overlapsContent) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              height: contentHeight,
              decoration: BoxDecoration(
                color: resolveParam(color) ?? resolveColor('primary99'),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24 * expandRatio),
                ),
                boxShadow: CustomTheme.shadow200,
              ),
              width: constraints.maxWidth,
              child: Stack(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                    child: SizedBox(
                      height: contentHeight,
                      width: constraints.maxWidth,
                      child: FittedBox(
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.bottomCenter,
                        child: Opacity(
                          opacity: expandRatio * expandRatio * expandRatio,
                          // opacity: 1,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                for (var i = 0;
                                    i < resolvedTabBarButtons.length;
                                    i++)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: _buildAppBarCard(
                                        expandRatio: expandRatio,
                                        label: resolvedTabBarButtons[i]
                                            ['label'],
                                        icon: resolvedTabBarButtons[i]['icon'],
                                        focus: resolvedTabBarButtons[i]
                                                ['focus'] ??
                                            false,
                                        action: resolvedTabBarButtons[i]
                                            ['action'],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerLeft,
                    height: 60,
                    child: Row(
                      children: [
                        canPop != true
                            ? const SizedBox(width: 16)
                            : Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.only(left: 18, right: 12),
                                child: InkWell(
                                  child: Icon(
                                    Icons.arrow_back_ios,
                                    size: 22,
                                    color: CustomTheme.t1,
                                  ),
                                  onTap: () {
                                    if (resolvedBackButtonRoute == null) {
                                      GoRouter.of(context).pop();
                                    } else {
                                      GoRouter.of(context)
                                          .go(resolvedBackButtonRoute);
                                    }
                                  },
                                ),
                              ),
                        if (resolvedTitle != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: resolvedTitle,
                          ),
                        const Spacer(),
                        ...resolvedTrailingButtons ?? [],
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAppBarCard({
    required double expandRatio,
    required String label,
    required String icon,
    required dynamic action,
    bool focus = false,
  }) {
    var resolvedAction = resolve(action);
    return GestureDetector(
      onTap: resolvedAction == null
          ? null
          : () {
              cubit?.invokeAction(
                action: resolvedAction,
                widgetArgs: widgetArgs,
              );
            },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color:
              focus ? resolveColor('primaryContainer') : resolveColor('white'),
          boxShadow: CustomTheme.shadow100,
          border: Border.all(
            strokeAlign: BorderSide.strokeAlignOutside,
            color: resolveColor('neutral95') ?? Colors.black,
            width: 1,
          ),
        ),
        // height: 60 * expandRatio,
        height: 60,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MiIcon.builder(ComponentConfig(
              cubit: cubit,
              widgetArgs: widgetArgs,
              config: {
                "icon": icon,
                "color": focus ? "white" : "black",
                "size": 22,
              }
            )),
            // const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 15,
                color: focus ? resolveColor("white") : resolveColor('primary'),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return null;
  }
}
