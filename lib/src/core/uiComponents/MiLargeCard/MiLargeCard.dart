import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiLockedOverlay/MiLockedOverlay.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class MiLargeCard extends MiStatefulWidget {
  final Param<String, String> highlightLine1 = const Param('highlightLine1');
  final Param<String, String> highlightLine2 = const Param('highlightLine2');
  final Param<List, List> sections = const Param('sections');
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<dynamic, dynamic> locked = const Param('locked');
  final Param<dynamic, dynamic> lockedAction = const Param('lockedAction');
  final Param<double, num> borderRadius = const Param(
    'borderRadius',
    defaultValue: 16,
    helper: DoubleHelper.get,
  );
  final Param<double, num> borderWidth = const Param(
    'borderWidth',
    defaultValue: 0,
    helper: DoubleHelper.get,
  );
  final Param<Color, String> borderColor = const Param(
    'borderColor',
    defaultValue: 'neutral90',
  );
  final Param<bool, bool> print = const Param('print');
  final Param<dynamic, dynamic> printAction = const Param('printAction');
  final Param<String, String> collapsibleText = const Param('collapsibleText');
  final Param<bool, bool> collapsible = const Param(
    'collapsible',
    defaultValue: false,
  );
  final Param<bool, bool> reverseCollapsible = const Param(
    'reverseCollapsible',
    defaultValue: false,
  );
  final Param<bool, bool> showCollapsibleText = const Param(
    'showCollapsibleText',
    defaultValue: false,
  );
  final Param<List, List> headerSection = const Param('headerSection');
  final Param<Color, String> cardHeaderColor = const Param('cardHeaderColor');
  final Param<dynamic, String> headerMainAxisAlignment = const Param(
    'headerMainAxisAlignment',
    defaultValue: 'start',
    helper: MainAxisAlignmentHelper.get,
  );
  final Param<dynamic, String> headerCrossAxisAlignment = const Param(
    'headerCrossAxisAlignment',
    defaultValue: 'center',
    helper: CrossAxisAlignmentHelper.get,
  );
  final Param<bool, bool> headerSectionFixedHeight = const Param(
    'headerSectionFixedHeight',
    defaultValue: false,
  );
  final Param<double, num> headerSectionHeight = const Param(
    'headerSectionHeight',
    defaultValue: 40,
    helper: DoubleHelper.get,
  );

  const MiLargeCard({super.key, required super.componentConfig});
  const MiLargeCard.builder(ComponentConfig componentConfig, {super.key})
    : super(componentConfig: componentConfig);

  static const String componentName = 'largeCard';
  @override
  String get getComponentName => componentName;

  @override
  State<MiLargeCard> createState() => _MiLargeCardState();
}

class _MiLargeCardState extends MiWidgetState<MiLargeCard> {
  bool? _isCollapsed;

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedAction = resolveParam(widget.action);
    var resolvedBorderRadius = resolveParam(widget.borderRadius)!;
    var resolvedBorderColor = resolveParam(widget.borderColor);
    var resolvedBorderWidth = resolveParam(widget.borderWidth)!;
    final isCollapsible = resolveParam(widget.collapsible) == true;
    final isReverseCollapsible =
        resolveParam(widget.reverseCollapsible) == true;

    _isCollapsed ??= isCollapsible ? !isReverseCollapsible : false;

    if (resolvedBorderColor == null && resolvedBorderWidth > 0) {
      resolvedBorderColor = resolveColor('primary');
    }
    final card = LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: isCollapsible
              ? () {
                  setState(() => _isCollapsed = !_isCollapsed!);
                }
              : resolvedAction == null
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
              color: resolveParam(widget.color) ?? resolveColor('white'),
              borderRadius: BorderRadius.circular(resolvedBorderRadius),
              border: resolvedBorderColor != null || resolvedBorderWidth > 0
                  ? Border.all(
                      color:
                          resolvedBorderColor ??
                          resolveColor('primary') ??
                          Colors.black,
                      width: resolvedBorderWidth,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color:
                      resolveColor('cardShadow') ??
                      Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(1, 1),
                ),
              ],
            ),
            child: Column(
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (resolveParam(widget.headerSection) != null)
                  Container(
                    height:
                        resolveParam(widget.headerSectionFixedHeight) == true
                        ? resolveParam(widget.headerSectionHeight) ?? 40
                        : null,
                    decoration: BoxDecoration(
                      color:
                          resolveParam(widget.cardHeaderColor) ??
                          resolveColor('white'),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment: resolveParam(
                          widget.headerMainAxisAlignment,
                        ),
                        crossAxisAlignment: resolveParam(
                          widget.headerCrossAxisAlignment,
                        ),
                        children: [
                          ..._resolvedHeaderSection(
                            constraints,
                            resolveParam(widget.headerSection),
                            isCollapsible,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (resolveParam(widget.highlightLine1) != null ||
                    resolveParam(widget.highlightLine2) != null ||
                    resolveParam(widget.sections) != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (resolveParam(widget.highlightLine1) != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: MiText.builder(
                              ComponentConfig(
                                cubit: cubit,
                                widgetArgs: widgetArgs,
                                config: {
                                  'text': resolveParam(widget.highlightLine1),
                                  'size': 16,
                                  'weight': 700,
                                },
                              ),
                            ),
                          ),
                        if (resolveParam(widget.highlightLine2) != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: MiText.builder(
                              ComponentConfig(
                                cubit: cubit,
                                widgetArgs: widgetArgs,
                                config: {
                                  'text': resolveParam(widget.highlightLine2),
                                  'weight': 600,
                                  'size': 14,
                                },
                              ),
                            ),
                          ),
                        ..._resolvedSections(
                          constraints,
                          resolveParam(widget.sections),
                          isCollapsible,
                        ),
                        if (isCollapsible &&
                            resolveParam(widget.showCollapsibleText) == true)
                          _buildShowHideRow(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (resolveParam(widget.locked) != true) return card;
    final resolvedLockedAction = resolveParam(widget.lockedAction);
    return MiLockedOverlay.card(
      child: card,
      onLockedTap: resolvedLockedAction == null
          ? null
          : () {
              cubit?.invokeAction(
                action: resolvedLockedAction,
                widgetArgs: widgetArgs,
              );
            },
      iconColor: resolveColor('onSurface'),
    );
  }

  Widget _buildShowHideRow() {
    final label = resolveParam(widget.collapsibleText) ?? 'Summary';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GestureDetector(
        onTap: () {
          setState(() => _isCollapsed = !_isCollapsed!);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isCollapsed! ? 'Show $label' : 'Hide $label',
              style: TextStyle(
                color: resolveColor('primary'),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(
              _isCollapsed!
                  ? Icons.arrow_drop_down_rounded
                  : Icons.arrow_drop_up_rounded,
              color: resolveColor('primary'),
              size: 32,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _resolvedSections(
    BoxConstraints constraints,
    List? sections,
    bool isCollapsible,
  ) {
    if (sections == null) {
      return [];
    }
    final showOnlyPinned = isCollapsible && _isCollapsed!;
    List<Widget?> finalSections = [];
    for (var section in sections) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        if (showOnlyPinned && (sectionMap['pin'] ?? true) != true) {
          continue;
        }
        finalSections.add(_buildSection(constraints, sectionMap, widgetArgs));
      }
    }
    return finalSections.whereType<Widget>().toList();
  }

  List<Widget> _resolvedHeaderSection(
    BoxConstraints constraints,
    List? headerSection,
    bool isCollapsible,
  ) {
    if (headerSection == null) {
      return [];
    }
    final showOnlyPinned = isCollapsible && _isCollapsed!;
    List<Widget?> finalheaderSection = [];
    for (var section in headerSection) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        if (showOnlyPinned && (sectionMap['pin'] ?? true) != true) {
          continue;
        }
        finalheaderSection.add(
          _buildSection(constraints, sectionMap, widgetArgs),
        );
      }
    }
    return finalheaderSection.whereType<Widget>().toList();
  }

  Widget? _buildSection(
    BoxConstraints constraints,
    Map section,
    Map? widgetArgs,
  ) {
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
    BoxConstraints constraints,
    Map section,
    Map? widgetArgs,
  ) {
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
                const SizedBox.shrink(),
        ],
      ),
    );
  }

  List<Widget> _listSectionItems(
    BoxConstraints constraints,
    Map section,
    List list,
    Map? widgetArgs,
  ) {
    final rawSpacing = section['spacing'] ?? 8;
    final itemSpacing = (rawSpacing is num ? rawSpacing.toDouble() : 8.0);
    final separatorConfig = section['separatorComponent'];
    final hasSeparator = separatorConfig is Map && separatorConfig.isNotEmpty;

    List<Widget> children = [];
    for (int i = 0; i < list.length; i++) {
      children.add(
        Padding(
          padding: EdgeInsets.only(bottom: itemSpacing),
          child: Builder(
            builder: (context) =>
                _listSectionItemBuilder(constraints, section, widgetArgs, i),
          ),
        ),
      );
      if (hasSeparator && i < list.length - 1) {
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: itemSpacing),
            child:
                cubit?.miFactory.build(separatorConfig, cubit!, widgetArgs) ??
                const SizedBox.shrink(),
          ),
        );
      }
    }
    return children;
  }

  Widget _listSectionItemBuilder(
    BoxConstraints constraints,
    Map section,
    Map? widgetArgs,
    int i,
  ) {
    Map newWidgetArgs = DataUtil.updateWidgetArgs(Map.from(widgetArgs ?? {}), [
      section['listKey'],
      '\${[$i]}',
    ]);
    if (section['childComponent'] != null) {
      var childComponent = resolve(
        section['childComponent'],
        widgetArgs: newWidgetArgs,
      );
      if (childComponent != null) {
        return _buildSection(constraints, childComponent, newWidgetArgs) ??
            const SizedBox.shrink();
      }
    }
    var resolvedLine1 = resolve(section['line1'], widgetArgs: newWidgetArgs);
    dynamic resolvedLine2;
    if (section['line2'] is String) {
      resolvedLine2 = resolve(section['line2'], widgetArgs: newWidgetArgs);
    } else if (section['line2'] is Map) {
      resolvedLine2 = _buildSection(
        constraints,
        section['line2'],
        newWidgetArgs,
      );
    }
    dynamic resolvedRightText;
    if (section['rightText'] != null) {
      var raw = resolve(section['rightText'], widgetArgs: newWidgetArgs);
      if (raw is String) {
        resolvedRightText = raw;
      } else if (raw is Map) {
        resolvedRightText = _buildSection(constraints, raw, newWidgetArgs);
      }
    }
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
                    widgetArgs: newWidgetArgs,
                    text: resolvedLine1,
                    size: 16,
                    weight: 400,
                  ),
                ),
              if (resolvedLine2 != null && resolvedLine2 is String)
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: newWidgetArgs,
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
          resolvedRightText is String
              ? MiText.internal(
                  cubit: cubit,
                  widgetArgs: newWidgetArgs,
                  text: resolvedRightText,
                  size: 18,
                  weight: 400,
                )
              : resolvedRightText is Widget
              ? resolvedRightText
              : const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildListSection(
    BoxConstraints constraints,
    Map section,
    Map? widgetArgs,
  ) {
    List? list = resolve(section['listKey'], widgetArgs: widgetArgs);
    if (list == null || list.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: (section['titleSpacing'] as num?)?.toDouble() ?? 8),
          child: MiText.internal(
            cubit: cubit,
            widgetArgs: widgetArgs,
            text: resolve(section['title'], widgetArgs: widgetArgs),
            size: 14,
            weight: 400,
          ),
        ),
        ..._listSectionItems(constraints, section, list, widgetArgs),
      ],
    );
  }

  Widget _buildTextMatrixSection(
    BoxConstraints constraints,
    Map section,
    Map? widgetArgs,
  ) {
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
      children: [for (var item in list) Flexible(child: item)],
    );
  }
}
