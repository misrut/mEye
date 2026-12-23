import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidgetOld.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MiLargeCardOld extends MiStatefulWidgetOld {
  final ParamDeprecated<String, String>? highlightLine1;
  final ParamDeprecated<String, String>? highlightLine2;
  final ParamDeprecated<List, List>? sections;
  final ParamDeprecated? action;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<double, num>? borderWidth;
  final ParamDeprecated<Color, String>? borderColor;
  final ParamDeprecated<bool, bool>? print;
  final ParamDeprecated<bool, bool>? collapsible;
  final ParamDeprecated? printAction;
  final ParamDeprecated? uniqueId;
  final ParamDeprecated<String, String>? collapsibleText;
  final ParamDeprecated<List, List>? headerSection;
  final ParamDeprecated<Color, String>? cardHeaderColor;

  const MiLargeCardOld(
      {super.key,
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
      required this.print,
      required this.collapsible,
      required this.printAction,
      required this.uniqueId,
      required this.collapsibleText,
      required this.headerSection,
      required this.cardHeaderColor});

  @override
  String get componentName => 'largeCardOld';

  @override
  String get uniqueKey =>
      '${resolveParam(uniqueId)?.hashCode}${resolveParam(highlightLine1)?.hashCode}${widgetArgs?.toString().hashCode}';

  final StateVariable<bool> collapsed = const StateVariable('collapsed', true);

  bool get isCollapsible => resolveParam(collapsible) ?? false;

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
    bool resolvedPrint = resolveParam(print) ?? false;
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            cubit?.invokeAction(
              action: resolveParam(action),
              widgetArgs: widgetArgs,
            );
            update(collapsed, !get(collapsed));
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
                        children: [
                          ..._resolvedHeaderSection(
                              constraints, resolveParam(headerSection))
                        ],
                      ),
                    ),
                  ),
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
                      ..._resolvedSections(constraints, resolveParam(sections)),
                      const SizedBox(height: 8),
                      _buildShowHideSummary(resolvedPrint),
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
    if (sections == null) {
      return [];
    }
    List<Widget?> finalSections = [];
    for (var section in sections) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        if (get(collapsed) && isCollapsible) {
          if ((sectionMap['pin'] ?? true) == true) {
            finalSections
                .add(_buildSection(constraints, sectionMap, widgetArgs));
          }
        } else {
          finalSections.add(_buildSection(constraints, sectionMap, widgetArgs));
        }
      }
    }
    return finalSections.whereType<Widget>().toList();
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
      case 'collapsible':
        return _buildCollapsibleSection(constraints, section, widgetArgs);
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
          padding: EdgeInsets.only(bottom: (section['titleSpacing'] as num?)?.toDouble() ?? 8),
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
                      resolve(section['line2'], widgetArgs: newWidgetArgs);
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
                      MiText.internal(
                        cubit: cubit,
                        widgetArgs: newWidgetArgs,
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

  Widget _buildCollapsibleSection(
      BoxConstraints constraints, Map section, Map? widgetArgs) {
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
            if (collapsed && isCollapsible) {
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

  Widget _buildShowHideSummary(bool toPrint) {
    String? resolvedCollapsibleText = resolveParam(collapsibleText);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        (toPrint)
            ? GestureDetector(
                onTap: () async {
                  cubit?.invokeAction(
                    action: resolveParam(printAction),
                    widgetArgs: widgetArgs,
                  );
                },
                child: Row(
                  children: [
                    Text(
                      "Print",
                      style: TextStyle(
                        color: resolveColor('primary'),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.print_outlined,
                      color: resolveColor('primary'),
                      size: 18,
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
        const Spacer(),
        (isCollapsible)
            ? Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      update(collapsed, !get(collapsed));
                    },
                    child: Text(
                      (get(collapsed))
                          ? "Show $resolvedCollapsibleText"
                          : "Hide $resolvedCollapsibleText",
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
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Future<void> printDoc() async {
    final font = await PdfGoogleFonts.robotoRegular();
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        theme: pw.ThemeData(
          defaultTextStyle: pw.TextStyle(
            font: font,
            renderingMode: PdfTextRenderingMode.fill,
          ),
        ),
        build: (pw.Context context) {
          return pw.LayoutBuilder(
            builder: (context, constraints) {
              return pw.Container(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (resolveParam(highlightLine1) != null)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 8),
                        child: pw.Text(
                          resolveParam(highlightLine1) ?? '',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    if (resolveParam(highlightLine2) != null)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 8),
                        child: pw.Text(
                          resolveParam(highlightLine2) ?? '',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ..._resolvedPwSections(constraints, resolveParam(sections)),
                  ],
                ),
              ); //
            },
          );
        },
      ),
    );
    final Uint8List pdf = await doc.save();
    Printing.layoutPdf(onLayout: (_) => pdf);
  }

  List<pw.Widget> _resolvedPwSections(
      pw.BoxConstraints? constraints, List? sections) {
    if (sections == null) {
      return [];
    }
    List<pw.Widget?> finalSections = [];
    for (var section in sections) {
      Map? sectionMap = resolve(section);
      if (sectionMap != null) {
        finalSections.add(_buildPwSection(constraints, sectionMap, widgetArgs));
      }
    }
    return finalSections.whereType<pw.Widget>().toList();
  }

  pw.Widget? _buildPwSection(
      pw.BoxConstraints? constraints, Map section, Map? widgetArgs) {
    switch (section['sectionType']) {
      case 'list':
        return _buildPwListSection(constraints, section, widgetArgs);
      case 'textMatrix':
        return _buildPwTextMatrixSection(constraints, section, widgetArgs);
      case 'collapsible':
        return _buildPwCollapsibleSection(constraints, section, widgetArgs);
    }
    return null;
  }

  pw.Widget _buildPwCollapsibleSection(
      pw.BoxConstraints? constraints, Map section, Map? widgetArgs) {
    if (section['sections'] == null) {
      return pw.SizedBox.shrink();
    }
    List<pw.Widget?> finalSections = [];
    for (var section in section['sections']) {
      Map? sectionMap = resolve(section, widgetArgs: widgetArgs);
      if (sectionMap != null) {
        finalSections.add(_buildPwSection(constraints, sectionMap, widgetArgs));
      }
    }
    finalSections = finalSections.whereType<pw.Widget>().toList();
    if (finalSections.isEmpty) {
      return pw.SizedBox.shrink();
    } else {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (var section in finalSections) section ?? pw.SizedBox.shrink(),
        ],
      );
    }
  }

  pw.Widget _buildPwTextMatrixSection(
      pw.BoxConstraints? constraints, Map section, Map? widgetArgs) {
    List<pw.Widget> list = [];
    if ((section['array'] as List? ?? []).isEmpty) {
      return pw.SizedBox.shrink();
    }
    for (var item in resolve(section['array'], widgetArgs: widgetArgs)) {
      item = resolve(item, widgetArgs: widgetArgs);
      Map itemMap = {};
      if (item is String) {
        itemMap = {
          "component": "text",
          "text": item,
          "size": section['size'] ?? 12,
          "weight": section['weight'] ?? 400,
          "color": section['color'] ?? "onSurface",
        };
      } else if (item is Map) {
        itemMap = item;
        itemMap['size'] = item['size'] ?? section['size'] ?? 16;
        itemMap['weight'] = item['weight'] ?? section['weight'] ?? 400;
        itemMap['color'] = item['color'] ?? section['color'] ?? "onSurface";
      }
      pw.Widget? itemWidget = pw.Text(
        itemMap['text'],
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.normal,
        ),
      );
      // pw.Widget? itemWidget = cubit?.miFactory
      //     .build(itemMap.cast(), cubit!, widgetArgs);
      list.add(itemWidget);
    }
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        for (var item in list)
          pw.Flexible(
            child: item,
          ),
      ],
    );
  }

  pw.Widget _buildPwListSection(
      pw.BoxConstraints? constraints, Map section, Map? widgetArgs) {
    List? list = resolve(section['listKey'], widgetArgs: widgetArgs);
    if (list == null || list.isEmpty) {
      return pw.SizedBox.shrink();
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Padding(
          padding: pw.EdgeInsets.only(bottom: (section['titleSpacing'] as num?)?.toDouble() ?? 8),
          child: pw.Text(
            resolve(section['title'], widgetArgs: widgetArgs) ?? '',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        for (int i = 0; i < list.length; i++)
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: section['spacing'] ?? 8),
            child: pw.Builder(
              builder: (context) {
                Map newWidgetArgs = DataUtil.updateWidgetArgs(
                    Map.from(widgetArgs ?? {}),
                    [section['listKey'], '\${[$i]}']);
                if (section['childComponent'] != null) {
                  var childComponent = resolve(section['childComponent'],
                      widgetArgs: newWidgetArgs);
                  if (childComponent != null) {
                    return _buildPwSection(
                            constraints, childComponent, newWidgetArgs) ??
                        pw.SizedBox.shrink();
                  }
                }
                var resolvedLine1 =
                    resolve(section['line1'], widgetArgs: newWidgetArgs);
                var resolvedLine2 =
                    resolve(section['line2'], widgetArgs: newWidgetArgs);
                var resolvedRightText =
                    resolve(section['rightText'], widgetArgs: newWidgetArgs);
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Flexible(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          if (resolvedLine1 != null)
                            pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 2),
                              child: pw.Text(
                                resolvedLine1,
                                style: const pw.TextStyle(
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          if (resolvedLine2 != null)
                            pw.Text(
                              resolvedLine2,
                              style: const pw.TextStyle(
                                fontSize: 12,
                              ),
                            )
                        ],
                      ),
                    ),
                    if (resolvedRightText != null)
                      pw.Text(
                        resolvedRightText,
                        style: const pw.TextStyle(
                          fontSize: 12,
                        ),
                      )
                  ],
                );
              },
            ),
          )
      ],
    );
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
        if (get(collapsed)) {
          if ((sectionMap['pin'] ?? true) == true) {
            finalheaderSection
                .add(_buildSection(constraints, sectionMap, widgetArgs));
          }
        } else {
          finalheaderSection
              .add(_buildSection(constraints, sectionMap, widgetArgs));
        }
      }
    }
    return finalheaderSection.whereType<Widget>().toList();
  }
}
