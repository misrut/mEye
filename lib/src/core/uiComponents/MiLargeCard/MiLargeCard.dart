import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiLargeCard extends MiStatelessWidget {
  final Param<String, String> highlightLine1 = const Param('highlightLine1');
  final Param<String, String> highlightLine2 = const Param('highlightLine2');
  final Param<List, List> sections = const Param('sections');
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<double, num> borderRadius = const Param('borderRadius', defaultValue: 16, helper: DoubleHelper.get);
  final Param<double, num> borderWidth = const Param('borderWidth', defaultValue: 0, helper: DoubleHelper.get);
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<bool, bool> print = const Param('print');
  final Param<dynamic, dynamic> printAction = const Param('printAction');
  final Param<String, String> collapsibleText = const Param('collapsibleText');
  final Param<List, List> headerSection = const Param('headerSection');
  final Param<Color, String> cardHeaderColor = const Param('cardHeaderColor');
  final Param<dynamic, String> headerMainAxisAlignment = const Param(
      'headerMainAxisAlignment',
      defaultValue: 'start',
      helper: MainAxisAlignmentHelper.get);
  final Param<dynamic, String> headerCrossAxisAlignment = const Param(
      'headerCrossAxisAlignment',
      defaultValue: 'center',
      helper: CrossAxisAlignmentHelper.get);

  const MiLargeCard({
    super.key,
    required super.componentConfig,
  });
  const MiLargeCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'largeCard';
  @override
  String get getComponentName => componentName;

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedAction = resolveParam(action);
    var resolvedBorderRadius = resolveParam(borderRadius)!;
    var resolvedBorderColor = resolveParam(borderColor);
    var resolvedBorderWidth = resolveParam(borderWidth)!;
    if (resolvedBorderColor == null && resolvedBorderWidth > 0) {
      resolvedBorderColor = resolveColor('primary');
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        debugPrint("constraints.maxWidth: ${constraints.maxWidth}");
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
            width: constraints.maxWidth,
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
            child: Column(
              children: [
                if (resolveParam(headerSection) != null)
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: resolveParam(cardHeaderColor) ??
                          resolveColor('white'),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment:
                            resolveParam(headerMainAxisAlignment),
                        crossAxisAlignment:
                            resolveParam(headerCrossAxisAlignment),
                        children: [
                          ..._resolvedHeaderSection(
                              constraints, resolveParam(headerSection))
                        ],
                      ),
                    ),
                  ),
                if (resolveParam(highlightLine1) != null ||
                    resolveParam(highlightLine2) != null ||
                    resolveParam(sections) != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (resolveParam(highlightLine1) != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: MiText.builder(ComponentConfig(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              config: {
                                'text': resolveParam(highlightLine1),
                                'size': 16,
                                'weight': 700,
                              },
                            )),
                          ),
                        if (resolveParam(highlightLine2) != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: MiText.builder(ComponentConfig(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              config: {
                                'text': resolveParam(highlightLine2),
                                'weight': 600,
                                'size': 14,
                              },
                            )),
                          ),
                        ..._resolvedSections(
                            constraints, resolveParam(sections)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _resolvedSections(BoxConstraints constraints, List? sections) {
    debugPrint("constraints.maxWidth: ${constraints.maxWidth}");
    if (sections == null) {
      return [];
    }
    List<Widget?> finalSections = [];
    for (var section in sections) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        finalSections.add(_buildSection(constraints, sectionMap, widgetArgs));
      }
    }
    return finalSections.whereType<Widget>().toList();
  }

  List<Widget> _resolvedHeaderSection(
      BoxConstraints constraints, List? headerSection) {
    if (headerSection == null) {
      return [];
    }
    List<Widget?> finalheaderSection = [];
    for (var section in headerSection) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        finalheaderSection
            .add(_buildSection(constraints, sectionMap, widgetArgs));
      }
    }
    return finalheaderSection.whereType<Widget>().toList();
  }

  Widget? _buildSection(
      BoxConstraints constraints, Map section, Map? widgetArgs) {
    if (section['component'] != null) {
      return cubit?.miFactory.build(section, cubit!, widgetArgs);
    }
    switch (section['sectionType']) {
      case 'button':
        return _buildButtonSection(constraints, section, widgetArgs);
      case 'list':
        return _buildListSection(constraints, section, widgetArgs);
      case 'textMatrix':
        return _buildTextMatrixSection(constraints, section, widgetArgs);
    }
    return null;
  }

  Widget _buildButtonSection(
      BoxConstraints constraints, Map section, Map? widgetArgs) {
    var resolvedLine1 = resolve(section['line1'], widgetArgs: widgetArgs);
    dynamic resolvedLine2;
    if (section['line2'] is String) {
      resolvedLine2 = resolve(section['line2'], widgetArgs: widgetArgs);
    } else if (section['line2'] is Map) {
      resolvedLine2 = _buildSection(constraints, section['line2'], widgetArgs);
    }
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
                if (resolvedLine2 != null && resolvedLine2 is String)
                  MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: resolvedLine2,
                    maxLines: 6,
                    weight: 400,
                  )
                else if (resolvedLine2 is Widget)
                  resolvedLine2,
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

  Widget _buildListSection(
      BoxConstraints constraints, Map section, Map? widgetArgs) {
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
                Map newWidgetArgs = DataUtil.updateWidgetArgs(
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
                dynamic resolvedLine2;
                if (section['line2'] is String) {
                  resolvedLine2 =
                      resolve(section['line2'], widgetArgs: widgetArgs);
                } else if (section['line2'] is Map) {
                  resolvedLine2 = _buildSection(
                      constraints, section['line2'], newWidgetArgs);
                }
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
                          if (resolvedLine2 != null && resolvedLine2 is String)
                            MiText.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              text: resolvedLine2,
                              size: 15,
                              weight: 400,
                            )
                          else if (resolvedLine2 is Widget)
                            resolvedLine2,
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

  Widget _buildTextMatrixSection(
      BoxConstraints constraints, Map section, Map? widgetArgs) {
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
      Widget? itemWidget = cubit?.miFactory.build(itemMap, cubit!, widgetArgs);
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
}
