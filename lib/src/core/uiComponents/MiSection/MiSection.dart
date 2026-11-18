import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/TextHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class MiSection extends MiStatelessWidget {
  final Param<Map, Map> sectionConfig = const Param('sectionConfig');

  const MiSection({
    super.key,
    required super.componentConfig,
  });

  static const String componentName = 'section';

  @override
  String get getComponentName => componentName;

  const MiSection.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiSection.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? sectionConfig,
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
              "sectionConfig": sectionConfig,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedSectionConfig = componentConfig.config;
    return _buildSection(resolvedSectionConfig ?? {}, widgetArgs) ??
        const SizedBox.shrink();
  }

  Widget? _buildSection(Map section, Map? widgetArgs) {
    switch (section['sectionType']) {
      case 'button':
        return _buildButtonSection(section, widgetArgs);
      case 'line':
        return _buildLineSection(section, widgetArgs);
      case 'list':
        return _buildListSection(section, widgetArgs);
      case 'horizontalList':
        return _buildHorizontalListSection(section, widgetArgs);
      case 'textMatrix':
        return _buildTextMatrixSection(section, widgetArgs);
      case 'collapsible':
        return _buildCollapsibleSection(section, widgetArgs);
      case 'iconAndText':
        return _buildIconAndTextSection(section, widgetArgs);
    }
    if (section['component'] != null) {
      return cubit?.miFactory.build(section, cubit!, widgetArgs);
    }
    return null;
  }

  Widget _buildIconAndTextSection(Map section, Map? widgetArgs) {
    Widget? icon;
    Widget? text;
    Widget? spacing;
    var resolvedSpacing = resolve(section['spacing'], widgetArgs: widgetArgs);
    var resolvedIcon = resolve(section['icon'], widgetArgs: widgetArgs);
    if (resolvedIcon is String) {
      icon = MiIcon.internal(
        cubit: cubit,
        widgetArgs: widgetArgs,
        icon: resolvedIcon,
      );
    } else {
      icon = cubit?.miFactory.build(resolvedIcon, cubit!, widgetArgs);
    }
    var resolvedText = resolve(section['text'], widgetArgs: widgetArgs);
    if (resolvedText is String) {
      text = MiText.internal(
        cubit: cubit,
        widgetArgs: widgetArgs,
        text: resolvedText,
        style: section['textStyle'],
      );
    } else {
      text = cubit?.miFactory.build(resolvedText, cubit!, widgetArgs);
    }
    if (resolvedSpacing != null) {
      spacing = SizedBox(width: resolvedSpacing.toDouble());
    } else if (resolvedIcon != null && resolvedText != null) {
      spacing = const SizedBox(width: 4);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon ?? const SizedBox.shrink(),
        if (spacing != null) spacing,
        Flexible(child: text ?? const SizedBox.shrink()),
      ],
    );
  }

  Widget _buildLineSection(Map section, Map? widgetArgs) {
    Widget? line;
    var resolvedLine = resolve(section['line'], widgetArgs: widgetArgs);
    if (resolvedLine != null) {
      Map? lineConfig = IMiWidgetBuilder.applyDefault(
        item: resolvedLine,
        componentName: MiText.componentName,
        defaults: section['defaults'],
      );
      if (lineConfig != null) {
        line = buildComponent(lineConfig, widgetArgs);
      } else {
        line = _buildSection(resolvedLine, widgetArgs);
      }
    }
    return line ?? const SizedBox.shrink();
  }

  Widget _buildButtonSection(Map section, Map? widgetArgs) {
    dynamic line1;
    var resolvedLine1 = resolve(section['line1'], widgetArgs: widgetArgs);
    if (resolvedLine1 != null) {
      Map? line1Config = IMiWidgetBuilder.applyDefault(
        item: resolvedLine1,
        componentName: MiText.componentName,
        defaults: {
          'maxLines': 4,
          'size': 15,
          'weight': 700,
        },
      );
      if (line1Config != null) {
        line1 = buildComponent(line1Config, widgetArgs);
      } else {
        line1 = _buildSection(resolvedLine1, widgetArgs);
      }
    }
    dynamic line2;
    var resolvedLine2 = resolve(section['line2'], widgetArgs: widgetArgs);
    if (resolvedLine2 != null) {
      Map? line2Config = IMiWidgetBuilder.applyDefault(
        item: resolvedLine2,
        componentName: MiText.componentName,
        defaults: {
          'maxLines': 6,
          'size': 16,
          'weight': 400,
        },
      );
      if (line2Config != null) {
        line2 = buildComponent(line2Config, widgetArgs);
      } else {
        line2 = _buildSection(resolvedLine2, widgetArgs);
      }
    }
    var image = resolve(section['image'], widgetArgs: widgetArgs);
    var imageSize = DoubleHelper.get(
            resolve(section['imageSize'], widgetArgs: widgetArgs)) ??
        32;
    return SizedBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (image != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                height: imageSize,
                width: imageSize,
                child: MiNetworkImage.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  imageUrl: image,
                  borderRadius: imageSize,
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (line1 is Widget)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: line1,
                  ),
                if (line2 is Widget) line2,
              ],
            ),
          ),
          if (section['button'] != null)
            cubit?.miFactory
                    .build(resolve(section['button']), cubit!, widgetArgs) ??
                const SizedBox.shrink()
        ],
      ),
    );
  }

  Widget _buildListSection(Map section, Map? widgetArgs) {
    List? list = resolve(section['listKey'], widgetArgs: widgetArgs);
    if (list == null || list.isEmpty) {
      return const SizedBox.shrink();
    }
    var title = resolve(section['title'], widgetArgs: widgetArgs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.only(bottom: (section['titleSpacing'] as num?)?.toDouble() ?? 8),
            child: MiText.internal(
              cubit: cubit,
              widgetArgs: widgetArgs,
              text: title,
              size: 14,
              weight: 400,
            ),
          ),
        for (int i = 0; i < list.length; i++)
          Padding(
            padding: EdgeInsets.only(
                bottom: DoubleHelper.get(section['spacing']) ?? 8),
            child: Builder(
              builder: (context) {
                Map newWidgetArgs = DataUtil.updateWidgetArgs(
                    Map.from(widgetArgs ?? {}),
                    [section['listKey'], '\${[$i]}']);
                if (section['childComponent'] != null) {
                  var childComponent = resolve(section['childComponent'],
                      widgetArgs: newWidgetArgs);
                  if (childComponent != null) {
                    return _buildSection(childComponent, newWidgetArgs) ??
                        const SizedBox.shrink();
                  }
                }
                dynamic line1;
                var resolvedLine1 =
                    resolve(section['line1'], widgetArgs: newWidgetArgs);
                if (resolvedLine1 != null) {
                  Map? line1Config = IMiWidgetBuilder.applyDefault(
                    item: resolvedLine1,
                    componentName: MiText.componentName,
                    defaults: {
                      'size': 16,
                      'weight': 400,
                    },
                  );
                  if (line1Config != null) {
                    line1 = buildComponent(line1Config, newWidgetArgs);
                  } else {
                    line1 = _buildSection(resolvedLine1, newWidgetArgs);
                  }
                }
                dynamic resolvedLine2;
                if (section['line2'] is String) {
                  resolvedLine2 =
                      resolve(section['line2'], widgetArgs: newWidgetArgs);
                } else if (section['line2'] is Map) {
                  resolvedLine2 =
                      _buildSection(section['line2'], newWidgetArgs);
                }
                dynamic resolvedRightText;
                if (section['rightText'] != null) {
                  var raw = resolve(section['rightText'], widgetArgs: newWidgetArgs);
                  if (raw is String) {
                    resolvedRightText = raw;
                  } else if (raw is Map) {
                    resolvedRightText = _buildSection(raw, newWidgetArgs);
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
                          if (line1 != null) line1,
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
                      resolvedRightText is String
                          ? MiText.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              text: resolvedRightText,
                              size: 18,
                              weight: 400,
                            )
                          : resolvedRightText is Widget
                              ? resolvedRightText
                              : const SizedBox.shrink(),
                  ],
                );
              },
            ),
          )
      ],
    );
  }

  Widget _buildHorizontalListSection(Map section, Map? widgetArgs) {
    List? list = resolve(section['listKey'], widgetArgs: widgetArgs);
    if (list == null || list.isEmpty) {
      return const SizedBox.shrink();
    }
    final double spacing =
        DoubleHelper.get(resolve(section['spacing'], widgetArgs: widgetArgs)) ?? 6.0;
    final double runSpacing =
        DoubleHelper.get(resolve(section['runSpacing'], widgetArgs: widgetArgs)) ?? 4.0;
    final bool wrap =
        resolve(section['wrap'], widgetArgs: widgetArgs) ?? true;
    final dynamic rawMaxItems =
        resolve(section['maxItems'] ?? section['maxFoldCount'], widgetArgs: widgetArgs);
    final int? maxItems =
        rawMaxItems is int ? rawMaxItems : int.tryParse(rawMaxItems?.toString() ?? '');
    bool isExpanded = false;

    return StatefulBuilder(
      builder: (context, setState) {
        int visibleCount = list.length;
        int remainingCount = 0;
        if (!isExpanded && maxItems != null && maxItems > 0 && list.length > maxItems) {
          visibleCount = maxItems - 1;
          remainingCount = list.length - visibleCount;
        }

        List<Widget> children = [];
        for (int i = 0; i < visibleCount; i++) {
          Map newWidgetArgs = DataUtil.updateWidgetArgs(
            Map.from(widgetArgs ?? {}),
            [section['listKey'], '\${[$i]}'],
          );
          if (section['childComponent'] != null) {
            var childComp = resolve(section['childComponent'], widgetArgs: newWidgetArgs);
            if (childComp != null) {
              Widget? built = _buildSection(childComp, newWidgetArgs);
              if (built != null) {
                children.add(built);
              }
            }
          }
        }

        if (remainingCount > 0) {
          Widget? foldedBadge;
          if (section['foldedComponent'] != null) {
            Map foldedWidgetArgs = Map.from(widgetArgs ?? {});
            foldedWidgetArgs['remainingCount'] = remainingCount;
            var foldedComp = resolve(section['foldedComponent'], widgetArgs: foldedWidgetArgs);
            if (foldedComp != null) {
              foldedBadge = _buildSection(foldedComp, foldedWidgetArgs);
            }
          } else {
            foldedBadge = Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: Text(
                '+$remainingCount',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                ),
              ),
            );
          }
          if (foldedBadge != null) {
            children.add(
              GestureDetector(
                onTap: () {
                  setState(() {
                    isExpanded = true;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: foldedBadge,
              ),
            );
          }
        } else if (isExpanded && maxItems != null && list.length > maxItems) {
          // Allow tapping to collapse back
          children.add(
            GestureDetector(
              onTap: () {
                setState(() {
                  isExpanded = false;
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: const Text(
                  'less',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          );
        }

        if (wrap) {
          return Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
        } else {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) SizedBox(width: spacing),
                ],
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildTextMatrixSection(Map section, Map? widgetArgs) {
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
        itemMap['size'] = item['size'] ??
            TextHelper.getSizeFromStyle(item['style'], cubit) ??
            section['size'] ??
            16;
        itemMap['weight'] = item['weight'] ??
            TextHelper.getWeightFromStyle(item['style'], cubit) ??
            section['weight'] ??
            400;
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

  Widget _buildCollapsibleSection(Map section, Map? widgetArgs) {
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
                finalSections.add(_buildSection(sectionMap, widgetArgs));
              }
            } else {
              finalSections.add(_buildSection(sectionMap, widgetArgs));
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
}
