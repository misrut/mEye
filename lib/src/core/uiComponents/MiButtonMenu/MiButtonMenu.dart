import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/IconDataHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';

class MiButtonMenu extends MiStatelessWidget {
  final Param<Map, Map> child = const Param('child');
  final Param<List, List> buttonTiles = const Param('buttonTiles');
  final Param<IconData, String> icon = const Param('icon',
      helper: IconDataHelper.get, defaultValue: 'more_vert');
  final Param<double, num> iconSize =
      const Param('iconSize', helper: DoubleHelper.get, defaultValue: 24);
  final Param<Color, String> iconColor =
      const Param('iconColor', defaultValue: 'onSurface');
  final Param<String, String> text = const Param('text');
  final Param<Color, String> textColor =
      const Param('textColor', defaultValue: 'onSurface');
  final Param<int, num> textSize = const Param('textSize', defaultValue: 15);
  final Param<int, num> textStyle = const Param('textStyle');

  static const String componentName = 'buttonMenu';
  @override
  String get getComponentName => componentName;

  const MiButtonMenu({
    super.key,
    required super.componentConfig,
  });

  const MiButtonMenu.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  Widget buildWidget(BuildContext context) {
    Widget? customChild;
    if (getRawValue(child) != null) {
      customChild = buildComponent(resolveParam(child));
    }
    return PopupMenuButton<Map>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: resolveColor('surface'),
      child: customChild ??
          Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MiIcon.builder(componentConfig.copyWith(
                  config: {
                    "icon": resolveParam(icon),
                    "color": resolveParam(iconColor),
                    "size": resolveParam(iconSize),
                  },
                )),
                if (resolveParam(text) != null) const SizedBox(width: 8),
                MiText.builder(componentConfig.copyWith(
                  config: {
                    "text": resolveParam(text),
                    "color": resolveParam(textColor),
                    "size": resolveParam(textSize),
                    "style": resolveParam(textStyle),
                    "weight": 600,
                  },
                )),
              ],
            ),
          ),
      itemBuilder: (context) {
        List resolvedButtonTiles = resolveParam(buttonTiles) ?? [];
        List finalButtons = [];
        for (var i = 0; i < resolvedButtonTiles.length; i++) {
          var resolvedButton = resolve(resolvedButtonTiles[i]);
          if (resolvedButton is Map) {
            finalButtons.add(resolvedButton);
          }
        }
        return finalButtons
            .map((e) => PopupMenuItem<Map>(
                  value: e as Map,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (e['icon'] != null) ...[
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: resolveColor('primary')?.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            resolve(IconDataHelper.get(e['icon'])),
                            color: resolveColor('primary'),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      MiText.builder(componentConfig.copyWith(config: {
                        "text": e['label'],
                        "color": 'onSurface',
                        "size": 15,
                        "weight": 600,
                      })),
                    ],
                  ),
                ))
            .toList();
      },
      onSelected: (position) async {
        cubit?.invokeAction(
          action: position['action'] ?? position['actionName'],
          widgetArgs: widgetArgs,
        );
      },
    );
  }
  // @override
  // Widget buildWidget(BuildContext context) {
  //   return GestureDetector(
  //     onTap: () {
  //       cubit?.invokeAction(
  //           actionName: resolveParam(action), widgetArgs: widgetArgs);
  //     },
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: resolveParam(color) ?? resolveColor('accent'),
  //         borderRadius:
  //             BorderRadius.circular(resolveParam(borderRadius) ?? 80),
  //       ),
  //       child: MiPadding(
  //         padding: padding,
  //         child: Param(processedLabel(label: label, icon: icon)),
  //       ),
  //     ),
  //   );
  // }
}
