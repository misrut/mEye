import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiSection extends MiStatelessWidget {
  final Param<Map, Map>? sectionConfig;

  const MiSection({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.sectionConfig,
  });

  MiSection.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? sectionConfig,
  })  : sectionConfig = Param(sectionConfig),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedSectionConfig = resolveParam(sectionConfig);
    return _buildSection(resolvedSectionConfig ?? {}, widgetArgs) ?? const SizedBox.shrink();
  }

  Widget? _buildSection(Map section, Map? widgetArgs) {
    switch (section['sectionType']) {
      case 'button':
        return _buildButtonSection(section, widgetArgs);
      case 'list':
        return _buildListSection(section, widgetArgs);
      case 'textMatrix':
        return _buildTextMatrixSection(section, widgetArgs);
      case 'collapsible':
        return _buildCollapsibleSection(section, widgetArgs);
    }
    if (section['component'] != null) {
      return cubit?.miFactory.build(section, cubit!, widgetArgs);
    }
    return null;
  }

  Widget _buildButtonSection(Map section, Map? widgetArgs) {
    dynamic line1 = resolve(section['line1'], widgetArgs: widgetArgs);
    dynamic resolvedLine1;
    if (line1 is String) {
      resolvedLine1 = line1;
    } else if (line1 is Map) {
      resolvedLine1 = _buildSection(line1, widgetArgs);
    }
    dynamic line2 = resolve(section['line2'], widgetArgs: widgetArgs);
    dynamic resolvedLine2;
    if (line2 is String) {
      resolvedLine2 = line2;
    } else if (line2 is Map) {
      resolvedLine2 = _buildSection(line2, widgetArgs);
    }
    return SizedBox(
      child: Row(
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
                      size: 15,
                      weight: 700,
                    ),
                  ),
                if (resolvedLine2 != null && resolvedLine2 is String)
                  MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: resolvedLine2,
                    maxLines: 6,
                    size: 16,
                    weight: 400,
                  )
                else if (resolvedLine2 is Widget)
                  resolvedLine2,
              ],
            ),
          ),
          if (section['button'] != null)
            cubit?.miFactory.build(resolve(section['button']), cubit!, widgetArgs) ??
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
                    return _buildSection(childComponent, newWidgetArgs) ??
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
                  resolvedLine2 =
                      _buildSection(section['line2'], newWidgetArgs);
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
