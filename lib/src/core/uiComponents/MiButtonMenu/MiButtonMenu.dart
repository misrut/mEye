import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiButtonMenu extends MiStatelessWidget {
  final Param<List, List> buttonTiles = const Param('buttonTiles');
  final Param<IconData, String> icon = const Param('icon',
      helper: IconDataHelper.get, defaultValue: 'more_vert');
  final Param<double, num> iconSize =
      const Param('iconSize', helper: DoubleHelper.get, defaultValue: 28);
  final Param<Color, String> iconColor =
      const Param('iconColor', defaultValue: 'onSurface');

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
    return PopupMenuButton<Map>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        // child: MiIcon.internal(
        //   cubit: cubit,
        //   widgetArgs: widgetArgs,
        //   icon: icon?.value ?? 'more_vert',
        //   color: iconColor?.value ?? 'onSurface',
        //   size: iconSize?.value ?? 28,
        // ),
        child: MiIcon.builder(componentConfig.copyWith(
          config: {
            "icon": resolveParam(icon),
            "color": resolveParam(iconColor),
            "size": resolveParam(iconSize),
          },
        )),
      ),
      itemBuilder: (context) {
        List resolvedButtonTiles = resolveParam(buttonTiles) ?? [];
        List finalButtons = [];
        for (var i = 0; i < resolvedButtonTiles.length; i++) {
          var resolvedButton = resolveParam(Param(resolvedButtonTiles[i]));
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
                      Icon(
                        resolve(
                          IconDataHelper.get(e['icon']),
                        ),
                        color: resolveColor('onSurface'),
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      // MiText.internal(
                      //   cubit: cubit,
                      //   widgetArgs: widgetArgs,
                      //   text: e['label'],
                      //   color: 'onSurface',
                      //   size: 15,
                      //   weight: 600,
                      // ),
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
          action: position['actionName'],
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
