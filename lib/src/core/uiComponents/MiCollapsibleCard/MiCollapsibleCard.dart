import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiCollapsibleCard extends MiStatefulWidget {
  final Param<String, String>? highlightLine1;
  final Param<String, String>? highlightLine2;
  final Param<List, List>? sections;
  final Param? action;
  final Param<double, num>? borderRadius;
  final Param<double, num>? borderWidth;
  final Param<Color, String>? borderColor;

  const MiCollapsibleCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.highlightLine1,
    required this.highlightLine2,
    required this.sections,
    required this.action,
    required this.borderRadius,
    required this.borderWidth,
    required this.borderColor,
  });

  @override
  String get componentName => 'collapsibleCard';

  @override
  String get uniqueKey =>
      '${resolveParam(highlightLine1)?.hashCode}${widgetArgs?.toString().hashCode}';

  final StateVariable<bool> collapsed = const StateVariable('collapsed', true);

  @override
  List<StateVariable> get getStateVariables => [collapsed];

  @override
  Future<void> initState() async {}

  @override
  Widget buildStatefulWidget(BuildContext context) {
    var resolvedBorderRadius = resolveParam(borderRadius) ?? 16;
    var resolvedBorderColor = resolveParam(borderColor);
    var resolvedBorderWidth = resolveParam(borderWidth) ?? 0;
    if (resolvedBorderColor == null && resolvedBorderWidth > 0) {
      resolvedBorderColor = resolveColor('primary');
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            cubit?.invokeAction(
              action: resolveParam(action),
              widgetArgs: widgetArgs,
            );
          },
          child: Container(
            width: constraints.maxWidth,
            // margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: resolveParam(color) ?? resolveColor('white'),
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              border: resolvedBorderColor != null || resolvedBorderWidth > 0
                  ? Border.all(
                      color: resolvedBorderColor ??
                          resolveColor('primary') ??
                          Colors.black,
                      width: resolvedBorderWidth,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: resolveColor('cardShadow') ??
                      Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(1, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (resolveParam(highlightLine1) != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolveParam(highlightLine1),
                      weight: 700,
                      size: 16,
                    ),
                  ),
                if (resolveParam(highlightLine2) != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolveParam(highlightLine2),
                      weight: 600,
                      size: 14,
                    ),
                  ),
                ..._resolvedSections(constraints, resolveParam(sections)),
                const SizedBox(height: 8),
                _buildShowHideSummary(),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _resolvedSections(BoxConstraints constraints, List? sections) {
    if (sections == null) {
      return [];
    }
    List<Widget?> finalSections = [];
    for (var section in sections) {
      Map sectionMap = resolve(section);
      if (get(collapsed)) {
        if ((sectionMap['pin'] ?? true) == true) {
          finalSections.add(_buildSection(constraints, section, widgetArgs));
        }
      } else {
        finalSections.add(_buildSection(constraints, section, widgetArgs));
      }
    }
    return finalSections.whereType<Widget>().toList();
  }

  Widget? _buildSection(BoxConstraints constraints, Map section,
      Map<String, dynamic>? widgetArgs) {
    switch (section['sectionType']) {
      case 'button':
        return _buildButtonSection(constraints, section, widgetArgs);
      case 'list':
        return _buildListSection(constraints, section, widgetArgs);
      case 'textMatrix':
        return _buildTextMatrixSection(constraints, section, widgetArgs);
      case 'collapsible':
        return _buildCollapsibleSection(constraints, section, widgetArgs);
    }
    if (section['component'] != null) {
      return cubit?.miFactory
          .build(section.cast<String, dynamic>(), cubit!, widgetArgs);
    }
    return null;
  }

  Widget _buildButtonSection(BoxConstraints constraints, Map section,
      Map<String, dynamic>? widgetArgs) {
    var resolvedLine1 = resolve(section['line1'], widgetArgs: widgetArgs);
    var resolvedLine2 = resolve(section['line2'], widgetArgs: widgetArgs);
    return SizedBox(
      width: constraints.maxWidth,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Column(
              children: [
                if (resolvedLine1 != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolvedLine1,
                      size: 14,
                      weight: 400,
                    ),
                  ),
                if (resolvedLine2 != null)
                  MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: resolvedLine2,
                    maxLines: 6,
                    weight: 400,
                  ),
              ],
            ),
          ),
          if (section['button'] != null)
            cubit?.miFactory.build(section['button'], cubit!, widgetArgs) ??
                const SizedBox.shrink()
        ],
      ),
    );
  }

  Widget _buildListSection(BoxConstraints constraints, Map section,
      Map<String, dynamic>? widgetArgs) {
    List? list = resolve(section['listKey'], widgetArgs: widgetArgs);
    if (list == null || list.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: section['titleSpacing'] ?? 8),
          child: MiText.internal(
            cubit: cubit,
            widgetArgs: widgetArgs,
            text: resolve(section['title'], widgetArgs: widgetArgs),
            size: 14,
            weight: 400,
          ),
        ),
        for (int i = 0; i < list.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: section['spacing'] ?? 8),
            child: Builder(
              builder: (context) {
                Map<String, dynamic> newWidgetArgs = DataUtil.updateWidgetArgs(
                    Map.from(widgetArgs ?? {}),
                    [section['listKey'], '\${[$i]}']);
                if (section['childComponent'] != null) {
                  var childComponent = resolve(section['childComponent'],
                      widgetArgs: newWidgetArgs);
                  if (childComponent != null) {
                    return _buildSection(
                            constraints, childComponent, newWidgetArgs) ??
                        const SizedBox.shrink();
                  }
                }
                var resolvedLine1 =
                    resolve(section['line1'], widgetArgs: newWidgetArgs);
                var resolvedLine2 =
                    resolve(section['line2'], widgetArgs: newWidgetArgs);
                var resolvedRightText =
                    resolve(section['rightText'], widgetArgs: newWidgetArgs);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (resolvedLine1 != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: MiText.internal(
                                cubit: cubit,
                                widgetArgs: widgetArgs,
                                text: resolvedLine1,
                                size: 16,
                                weight: 400,
                              ),
                            ),
                          if (resolvedLine2 != null)
                            MiText.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              text: resolvedLine2,
                              size: 15,
                              weight: 400,
                            ),
                        ],
                      ),
                    ),
                    if (resolvedRightText != null)
                      MiText.internal(
                        cubit: cubit,
                        widgetArgs: widgetArgs,
                        text: resolvedRightText,
                        size: 18,
                        weight: 400,
                      ),
                  ],
                );
              },
            ),
          )
      ],
    );
  }

  Widget _buildTextMatrixSection(BoxConstraints constraints, Map section,
      Map<String, dynamic>? widgetArgs) {
    List<Widget> list = [];
    if ((section['array'] as List? ?? []).isEmpty) {
      return const SizedBox.shrink();
    }
    for (var item in resolve(section['array'], widgetArgs: widgetArgs)) {
      item = resolve(item, widgetArgs: widgetArgs);
      Map itemMap = {};
      if (item is String) {
        itemMap = {
          "component": "text",
          "text": item,
          "size": section['size'] ?? 16,
          "weight": section['weight'] ?? 400,
          "color": section['color'] ?? "onSurface",
        };
      } else if (item is Map) {
        itemMap = item;
        itemMap['size'] = item['size'] ?? section['size'] ?? 16;
        itemMap['weight'] = item['weight'] ?? section['weight'] ?? 400;
        itemMap['color'] = item['color'] ?? section['color'] ?? "onSurface";
      }
      Widget? itemWidget = cubit?.miFactory
          .build(itemMap.cast<String, dynamic>(), cubit!, widgetArgs);
      if (itemWidget != null) {
        list.add(itemWidget);
      }
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var item in list)
          Flexible(
            child: item,
          ),
      ],
    );
  }

  Widget _buildCollapsibleSection(BoxConstraints constraints, Map section,
      Map<String, dynamic>? widgetArgs) {
    if (section['sections'] == null) {
      return const SizedBox.shrink();
    }
    bool collapsed = true;
    return StatefulBuilder(
      builder: (context, setState) {
        List<Widget?> finalSections = [];
        for (var section in section['sections']) {
          Map? sectionMap = resolve(section, widgetArgs: widgetArgs);
          if (sectionMap != null) {
            if (collapsed) {
              if ((sectionMap['pin'] ?? true) == true) {
                finalSections
                    .add(_buildSection(constraints, sectionMap, widgetArgs));
              }
            } else {
              finalSections
                  .add(_buildSection(constraints, sectionMap, widgetArgs));
            }
          }
        }
        finalSections = finalSections.whereType<Widget>().toList();
        if (finalSections.isEmpty) {
          return const SizedBox.shrink();
        }
        return GestureDetector(
          onTap: () {
            setState(() {
              collapsed = !collapsed;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var section in finalSections)
                section ?? const SizedBox.shrink(),
              Text(
                collapsed ? 'View Details' : 'Hide Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: resolveColor('accent'),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildShowHideSummary() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            update(collapsed, !get(collapsed));
          },
          child: Text(
            (get(collapsed)) ? "Show Order Summary" : "Hide Order Summary",
            style: TextStyle(
              color: resolveColor('primary'),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // SizedBox(width: 10),
        Icon(
          (get(collapsed))
              ? Icons.arrow_drop_down_rounded
              : Icons.arrow_drop_up_rounded,
          color: resolveColor('primary'),
          size: 32,
        ),
      ],
    );
  }
}
