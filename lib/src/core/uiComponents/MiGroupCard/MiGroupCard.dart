import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiGroupCard extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<List, String>? listKey;
  final ParamDeprecated<double, num>? spacing;
  final ParamDeprecated<bool, bool>? searchable;
  final ParamDeprecated<String, String>? title;
  final ParamDeprecated<String, String>? titleColor;
  final ParamDeprecated<double, num>? titleSize;
  final ParamDeprecated<List, List>? buttons;
  final ParamDeprecated<Map, Map>? childComponent;
  final ParamDeprecated<String, String>? emptyDisplayText;
  final ParamDeprecated<String, String>? layoutConfig;
  // final Map? childComponent;

  const MiGroupCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.listKey,
    required this.spacing,
    required this.searchable,
    required this.title,
    required this.titleColor,
    required this.titleSize,
    required this.buttons,
    required this.childComponent,
    this.emptyDisplayText,
    this.layoutConfig,
  });

  MiGroupCard.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? listKey,
    String? innerListKey,
    double? spacing,
    bool? searchable,
    String? title,
    String? titleColor,
    num? titleSize,
    List? buttons,
    Map? childComponent,
    String? emptyDisplayText,
    String? layoutConfig,
  })  : listKey = ParamDeprecated(listKey),
        spacing = ParamDeprecated(spacing, DoubleHelper.get),
        searchable = ParamDeprecated(searchable),
        title = ParamDeprecated(title),
        titleSize = ParamDeprecated(titleSize, DoubleHelper.get),
        buttons = ParamDeprecated(buttons),
        childComponent = ParamDeprecated(childComponent),
        emptyDisplayText = ParamDeprecated(emptyDisplayText),
        layoutConfig = ParamDeprecated(layoutConfig),
        titleColor = ParamDeprecated(titleColor),
        super(
            color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
            width: ParamDeprecated(width, DoubleHelper.get),
            height: ParamDeprecated(height, DoubleHelper.get),
            padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
            margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
            alignment: ParamDeprecated(alignment, AlignmentHelper.get));

  @override
  Widget buildWidget(BuildContext context) {
    if (listKey == null) {
      return const SizedBox.shrink();
    }
    var resolvedTitleSize = resolveParam(titleSize) ?? 24;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: resolveParam(title),
                  color: resolveParam(titleColor) ?? 't1',
                  size: resolvedTitleSize,
                  weight: 800,
                  maxLines: 2,
                ),
              ),
              MiRow(
                cubit: cubit,
                widgetArgs: widgetArgs,
                children: buttons,
                spacing:
                    const ParamDeprecated<double, num>(12, DoubleHelper.get),
                runSpacing:
                    const ParamDeprecated<double, num>(2, DoubleHelper.get),
                mainAxisAlignment:
                    const ParamDeprecated('end', WrapAlignmentHelper.get),
                runAxisAlignment:
                    const ParamDeprecated('end', WrapAlignmentHelper.get),
              )
              // _buildAddMemberButton(context),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MiListView(
          cubit: cubit,
          widgetArgs: widgetArgs,
          padding: padding,
          margin: margin,
          alignment: alignment,
          color: color,
          width: width,
          height: height,
          listKey: listKey,
          spacing: spacing,
          childComponent: childComponent,
          searchable: searchable,
          emptyDisplayText: emptyDisplayText,
          layoutConfig: layoutConfig,
        )
      ],
    );
  }
}
