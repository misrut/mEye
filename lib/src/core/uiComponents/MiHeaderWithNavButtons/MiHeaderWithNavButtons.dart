import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiHeaderWithNavButtons extends MiStatelessWidget {
  final Param<List, List> tabBarButtons =
      const Param('tabBarButtons', requiresBuild: true);
  final Param<List, List> trailingButtons =
      const Param('trailingButtons', requiresBuild: true);

  static const String componentName = 'headerWithNavButtons';
  @override
  String get getComponentName => componentName;

  const MiHeaderWithNavButtons({
    super.key,
    required super.componentConfig,
  });

  const MiHeaderWithNavButtons.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  MiHeaderWithNavButtons.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? tabBarButtons,
    List? trailingButtons,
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
              "tabBarButtons": tabBarButtons,
              "trailingButtons": trailingButtons,
            },
          ),
        );

  @override
  Widget build(BuildContext context) {
    var resolvedTrailingButtons = resolveParam(trailingButtons);
    var resolvedTabBarButtons = resolveParam(tabBarButtons) ?? [];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: resolveParam(height) ?? 100,
          decoration: BoxDecoration(
            color: resolveParam(color) ?? Colors.white,
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
          ),
          width: constraints.maxWidth,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
            child: Row(
              children: [
                // Tab Bar Buttons
                Expanded(
                  child: Row(
                    children: [
                      for (var i = 0; i < resolvedTabBarButtons.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _buildNavButton(
                              label: resolvedTabBarButtons[i]['label'],
                              icon: resolvedTabBarButtons[i]['icon'],
                              focus: resolvedTabBarButtons[i]['focus'] ?? false,
                              action: resolvedTabBarButtons[i]['action'],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Trailing Buttons
                ...(resolvedTrailingButtons ?? []),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavButton({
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
              // focus = !focus;
              cubit?.invokeAction(
                action: resolvedAction,
                widgetArgs: widgetArgs,
              );
            },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: focus
              ? const Color(0xFFFFB74D)
              : Colors.white, // Gold/orange for active, white for inactive
          border: focus
              ? null
              : Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
        ),
        height: 60,
        // padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MiIcon.builder(
              ComponentConfig(
                cubit: cubit,
                widgetArgs: widgetArgs,
                config: {
                  "icon": icon,
                  "color": focus
                      ? "black"
                      : "accent",
                  "size": 24,
                },
              ),
            ),
            const SizedBox(height: 4),
            MiText.builder(
              ComponentConfig(
                cubit: cubit,
                widgetArgs: widgetArgs,
                config: {
                  "text": label,
                  "color": focus ? "black" : "secondary",
                  "size": 14,
                  "weight": 700,
                },
              ),
            ),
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
