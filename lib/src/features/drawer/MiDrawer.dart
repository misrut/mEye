import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiDrawer extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? imageUrl;
  final ParamDeprecated<String, String>? title;
  final ParamDeprecated<List, List>? tiles;
  final ParamDeprecated<List, List>? buttons;
  final ParamDeprecated<Map, Map>? bottomTile;
  final ParamDeprecated<Map, Map>? footer;

  const MiDrawer({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.imageUrl,
    required this.title,
    required this.tiles,
    required this.buttons,
    required this.bottomTile,
    required this.footer,
  });

  MiDrawer.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? imageUrl,
    String? title,
    List? tiles,
    List? buttons,
    Map? bottomTile,
    Map? footer,
  })  : imageUrl = ParamDeprecated(imageUrl),
        title = ParamDeprecated(title),
        tiles = ParamDeprecated(tiles),
        buttons = ParamDeprecated(buttons),
        bottomTile = ParamDeprecated(bottomTile),
        footer = ParamDeprecated(footer),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  MiDrawer.fromConfig({
    super.key,
    super.cubit,
    super.widgetArgs,
    Map? config,
  })  : imageUrl = ParamDeprecated(config?['imageUrl']),
        title = ParamDeprecated(config?['title']),
        tiles = ParamDeprecated(config?['tiles']),
        buttons = ParamDeprecated(config?['buttons']),
        bottomTile = ParamDeprecated(config?['bottomTile']),
        footer = ParamDeprecated(config?['footer']),
        super(
          color: ParamDeprecated(
              config?['color'], cubit?.themeRepository.helper.get),
          width: ParamDeprecated(config?['width'], DoubleHelper.get),
          height: ParamDeprecated(config?['height'], DoubleHelper.get),
          padding: ParamDeprecated(config?['padding'], EdgeInsetsHelper.get),
          margin: ParamDeprecated(config?['margin'], EdgeInsetsHelper.get),
          alignment: ParamDeprecated(config?['alignment'], AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedImageUrl = resolveParam(imageUrl);
    var resolvedTitle = resolveParam(title);
    var resolvedTiles = resolveParam(tiles);
    var resolvedButtons = resolveParam(buttons);
    var resolvedBottomTile = resolveParam(bottomTile);
    var resolvedFooter = resolveParam(footer);
    return SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        return Container(
          color: resolveColor('white'),
          width: 310,
          height: constraints.maxHeight,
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
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            resolvedTitle,
                            style: TextStyle(
                              color: resolveColor('t1'),
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (resolvedButtons != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: buildButtons(resolvedButtons),
                        ),
                      const Divider(),
                      const SizedBox(height: 8),
                      if (resolvedTiles != null)
                        buildTiles(context: context, tiles: resolvedTiles),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 4),
                if (resolvedBottomTile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: buildBottomTile(
                        context: context, tile: resolvedBottomTile),
                  ),
                if (resolvedFooter != null) buildFooter(footer: resolvedFooter),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget buildButtons(List buttons) {
    List resolvedButtons = [];
    for (var button in buttons) {
      if (button is Map) {
        Widget? resolvedButton =
            cubit?.miFactory.build(button, cubit!, widgetArgs);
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
  }) {
    Map resolvedTile = resolve(tile) ?? {};
    return resolvedTile.isNotEmpty
        ? InkWell(
            onTap: () {
              Scaffold.of(context).closeDrawer();
              GoRouter.of(context).go(resolvedTile['routeUrl']);
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: (GoRouterState.of(context).matchedLocation ==
                            resolvedTile['routeUrl'])
                        ? resolveColor('secondaryContainer')
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  height: 52,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(width: 20),
                      if (resolvedTile['icon'] != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: MiIcon.builder(
                            ComponentConfig(
                              cubit: cubit,
                              config: {
                                "icon": resolvedTile['icon'],
                                "color": 'primary',
                                "size": 24,
                              },
                            )
                          ),
                        ),
                      Text(
                        resolvedTile['label'],
                        style: TextStyle(
                          color: resolveColor('primary'),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
          resolvedTiles.add(buildTile(context: context, tile: tile));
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
  }) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(5, 12, 10, 12),
      ),
      onPressed: () {
        Scaffold.of(context).closeDrawer();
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
                    "color": 'primary',
                    "size": 28,
                  },
                ),
              ),
            ),
          Text(
            tile['label'],
            style: TextStyle(
              color: resolveColor('primary'),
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
