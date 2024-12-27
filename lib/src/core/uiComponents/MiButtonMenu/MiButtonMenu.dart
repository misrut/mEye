import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiButtonMenu extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<List, List>? buttonTiles;
  final ParamDeprecated<IconData, String>? icon;
  final ParamDeprecated<double, num>? iconSize;
  final ParamDeprecated<Color, String>? iconColor;

  const MiButtonMenu({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.buttonTiles,
    required this.icon,
    required this.iconSize,
    required this.iconColor,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return PopupMenuButton<Map>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: MiIcon.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          icon: icon?.value ?? 'more_vert',
          color: iconColor?.value ?? 'onSurface',
          size: iconSize?.value ?? 28,
        ),
      ),
      itemBuilder: (context) {
        List resolvedButtonTiles = resolveParam(buttonTiles) ?? [];
        List finalButtons = [];
        for (var i = 0; i < resolvedButtonTiles.length; i++) {
          var resolvedButton =
              resolveParam(ParamDeprecated(resolvedButtonTiles[i]));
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
                        resolveParam(
                            ParamDeprecated(e['icon'], IconDataHelper.get)),
                        color: resolveColor('onSurface'),
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      MiText.internal(
                        cubit: cubit,
                        widgetArgs: widgetArgs,
                        text: e['label'],
                        color: 'onSurface',
                        size: 15,
                        weight: 600,
                      ),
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
