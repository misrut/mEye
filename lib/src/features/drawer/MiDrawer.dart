import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiLockedOverlay/MiLockedOverlay.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';

class MiDrawer extends MiStatelessWidget {
  final Param<String, String> imageUrl = const Param('imageUrl');
  final Param<String, String> title = const Param('title');
  final Param<String, String> subtitle = const Param('subtitle');
  final Param<List, List> tiles = const Param('tiles');
  final Param<List, List> buttons = const Param('buttons');
  final Param<Map, Map> bottomTile = const Param('bottomTile');
  final Param<Map, Map> bottomTile2 = const Param('bottomTile2');
  final Param<Map, Map> footer = const Param('footer');
  final Param<Color, String> highlightColor = const Param('highlightColor');
  final Param<Color, String> buttonTextColor = const Param('buttonTextColor');
  final Param<bool, bool> permanent = const Param('permanent');

  static const String componentName = 'drawer';

  @override
  String get getComponentName => componentName;

  const MiDrawer({
    super.key,
    required super.componentConfig,
  });

  const MiDrawer.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedImageUrl = resolveParam(imageUrl);
    var resolvedTitle = resolveParam(title);
    var resolvedSubtitle = resolveParam(subtitle);
    var resolvedTiles = resolveParam(tiles);
    var resolvedButtons = resolveParam(buttons);
    var resolvedBottomTile = resolveParam(bottomTile);
    var resolvedBottomTile2 = resolveParam(bottomTile2);
    var resolvedFooter = resolveParam(footer);
    final bool isPermanent = resolveParam(permanent) ?? false;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: 310,
            height: constraints.maxHeight,
            decoration: BoxDecoration(
              color: resolveParam(color) ?? resolveColor('white'),
              border: isPermanent
                  ? Border(
                      right: BorderSide(
                        color: resolveColor('surfaceContainerHigh') ??
                            Colors.grey,
                      ),
                    )
                  : null,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 16, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(width: 20),
                        resolvedImageUrl == null
                            ? const SizedBox.shrink()
                            : SizedBox(
                                height: 52,
                                width: 52,
                                child: MiNetworkImage.internal(
                                  imageUrl: resolvedImageUrl,
                                ),
                              ),
                        const Spacer(),
                        if (!isPermanent)
                          GestureDetector(
                            onTap: () {
                              Scaffold.of(context).closeDrawer();
                            },
                            child: const Icon(Icons.close, size: 30),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        if (resolvedTitle != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              resolvedTitle,
                              maxLines: 3,
                              style: TextStyle(
                                color: resolveColor('t1'),
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (resolvedSubtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              resolvedSubtitle,
                              maxLines: 3,
                              style: TextStyle(
                                color: resolveColor('t5'),
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        if (resolvedButtons != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: buildButtons(resolvedButtons),
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  if (resolvedTiles != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: buildTiles(
                        context: context,
                        tiles: resolvedTiles,
                        isPermanent: isPermanent,
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 4),
                  if (resolvedBottomTile != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: buildBottomTile(
                        context: context,
                        tile: resolvedBottomTile,
                        isPermanent: isPermanent,
                      ),
                    ),
                  if (resolvedBottomTile2 != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: buildBottomTile2(
                        context: context,
                        tile: resolvedBottomTile2,
                        isPermanent: isPermanent,
                      ),
                    ),
                  if (resolvedFooter != null)
                    buildFooter(footer: resolvedFooter),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildButtons(List buttons) {
    List resolvedButtons = [];
    for (var button in buttons) {
      if (button is Map) {
        Widget? resolvedButton =
            cubit?.miFactory.build(resolve(button), cubit!, widgetArgs);
        if (resolvedButton != null) {
          resolvedButtons.add(resolvedButton);
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [...resolvedButtons],
    );
  }

  Widget buildTile({
    required BuildContext context,
    required Map tile,
    bool isPermanent = false,
  }) {
    Map resolvedTile = resolve(tile) ?? {};
    bool highlight = resolvedTile['highlight'] ?? false;
    if (GoRouterState.of(context).matchedLocation == resolvedTile['routeUrl']) {
      highlight = true;
    }
    final bool isLocked = resolve(resolvedTile['locked']) == true;
    final lockedAction = resolve(resolvedTile['lockedAction']);
    return resolvedTile.isNotEmpty
        ? InkWell(
            onTap: () {
              if (!isPermanent) {
                Scaffold.of(context).closeDrawer();
              }
              if (isLocked) {
                if (lockedAction != null) {
                  cubit?.invokeAction(
                    action: lockedAction,
                    widgetArgs: widgetArgs,
                  );
                }
                return;
              }
              GoRouter.of(context).go(resolvedTile['routeUrl']);
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: (highlight)
                        ? resolveParam(highlightColor) ??
                            resolveColor('secondaryContainer')
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  height: 52,
                  child: MiLockedOverlay.fadeIfLocked(
                    locked: isLocked,
                    child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(width: 16),
                      if (resolvedTile['icon'] != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: MiIcon.builder(ComponentConfig(
                            cubit: cubit,
                            config: {
                              "icon": resolvedTile['icon'],
                              "color":
                                  getRawValue(buttonTextColor) ?? 'primary',
                              "size": 24,
                            },
                          )),
                        ),
                      Flexible(
                        child: Text(
                          resolvedTile['label'],
                          style: TextStyle(
                            color: resolveParam(buttonTextColor) ??
                                resolveColor('primary'),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isLocked) ...[
                        const Spacer(),
                        MiLockedOverlay.rowIcon(
                          color: resolveColor('onSurface'),
                        ),
                      ],
                    ],
                  ),
                  ),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();
  }

  Widget buildTiles({
    required BuildContext context,
    required List tiles,
    bool isPermanent = false,
  }) {
    List<Widget> resolvedTiles = [];
    for (var tile in tiles) {
      if (tile is Map) {
        if (tile['component'] != null) {
          Widget? resolvedTile =
              cubit?.miFactory.build(tile, cubit!, widgetArgs);
          if (resolvedTile != null) {
            resolvedTiles.add(resolvedTile);
          }
        } else {
          resolvedTiles.add(buildTile(
            context: context,
            tile: tile,
            isPermanent: isPermanent,
          ));
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: resolvedTiles,
    );
  }

  Widget buildBottomTile({
    required BuildContext context,
    required Map tile,
    bool isPermanent = false,
  }) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(5, 12, 10, 12),
      ),
      onPressed: () {
        if (!isPermanent) {
          Scaffold.of(context).closeDrawer();
        }
        String navigationType = tile['navigationType'] ?? 'go';
        cubit?.invokeAction(
          action: {
            "actionType": "navigate",
            "navigationType": navigationType,
            "pageUrl": tile['routeUrl'],
          },
          widgetArgs: widgetArgs,
        );
      },
      child: Row(
        children: [
          const SizedBox(width: 20),
          const SizedBox(width: 10),
          if (tile['icon'] != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: MiIcon.builder(
                ComponentConfig(
                  cubit: cubit,
                  config: {
                    "icon": tile['icon'],
                    "color": 'secondary40',
                    "size": 28,
                  },
                ),
              ),
            ),
          Text(
            tile['label'],
            style: TextStyle(
              color: resolveColor('secondary40'),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomTile2({
    required BuildContext context,
    required Map tile,
    bool isPermanent = false,
  }) {
    String tileColor = tile['color'] ?? 'secondary40';
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(5, 12, 10, 12),
      ),
      onPressed: () {
        if (!isPermanent) {
          Scaffold.of(context).closeDrawer();
        }
        if (tile['action'] != null && tile['action'] is Map) {
          cubit?.invokeAction(
            action: Map<String, dynamic>.from(tile['action'] as Map),
            widgetArgs: widgetArgs,
          );
        } else if (tile['routeUrl'] != null) {
          String navigationType = tile['navigationType'] ?? 'go';
          cubit?.invokeAction(
            action: {
              "actionType": "navigate",
              "navigationType": navigationType,
              "pageUrl": tile['routeUrl'],
            },
            widgetArgs: widgetArgs,
          );
        }
      },
      child: Row(
        children: [
          const SizedBox(width: 20),
          const SizedBox(width: 10),
          if (tile['icon'] != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: MiIcon.builder(
                ComponentConfig(
                  cubit: cubit,
                  config: {
                    "icon": tile['icon'],
                    "color": tileColor,
                    "size": 28,
                  },
                ),
              ),
            ),
          Text(
            tile['label'] ?? '',
            style: TextStyle(
              color: resolveColor(tileColor),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFooter({
    required Map footer,
  }) {
    Widget? resolvedFooter = cubit?.miFactory.build(footer, cubit!, widgetArgs);
    if (resolvedFooter != null) {
      return resolvedFooter;
    }
    return const SizedBox.shrink();
  }
}
