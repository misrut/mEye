import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiSection extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Map, Map>? sectionConfig;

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
  })  : sectionConfig = ParamDeprecated(sectionConfig),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedSectionConfig = resolveParam(sectionConfig);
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
                if (resolvedLine1 != null && resolvedLine1 is String)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolvedLine1,
                      size: 15,
                      weight: 700,
                    ),
                  )
                else if (resolvedLine1 is Widget)
                  resolvedLine1,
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
            padding: EdgeInsets.only(bottom: section['titleSpacing'] ?? 8),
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
                    resolve(section['line1'], widgetArgs: widgetArgs);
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
