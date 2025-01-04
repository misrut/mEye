import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiGroupCard extends MiStatelessWidget {
  final MiFactory? miFactory;
  final Param<List, String>? listKey;
  final Param<double, num>? spacing;
  final Param<bool, bool>? searchable;
  final Param<String, String>? title;
  final Param<String, String>? titleColor;
  final Param<double, num>? titleSize;
  final Param<List, List>? buttons;
  final Param<Map, Map>? childComponent;
  final Param<String, String>? emptyDisplayText;
  final Param<String, String>? layoutConfig;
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
    required this.miFactory,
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
    MiFactory? miFactory,
    Map? childComponent,
    String? emptyDisplayText,
    String? layoutConfig,
  })  : listKey = Param(listKey),
        spacing = Param(spacing, DoubleHelper.get),
        searchable = Param(searchable),
        title = Param(title),
        titleSize = Param(titleSize, DoubleHelper.get),
        buttons = Param(buttons),
        miFactory = cubit?.miFactory,
        childComponent = Param(childComponent),
        emptyDisplayText = Param(emptyDisplayText),
        layoutConfig = Param(layoutConfig),
        titleColor = Param(titleColor),
        super(
            color: Param(color, cubit?.themeRepository.helper.get),
            width: Param(width, DoubleHelper.get),
            height: Param(height, DoubleHelper.get),
            padding: Param(padding, EdgeInsetsHelper.get),
            margin: Param(margin, EdgeInsetsHelper.get),
            alignment: Param(alignment, AlignmentHelper.get));

  @override
  Widget buildWidget(BuildContext context) {
    if (listKey == null || miFactory == null) {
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
                  color: resolveParam(titleColor)?? 't1',
                  size: resolvedTitleSize,
                  weight: 800,
                  maxLines: 2,
                ),
              ),
              MiRow(
                cubit: cubit,
                widgetArgs: widgetArgs,
                children: buttons,
                spacing: const Param<double, num>(12, DoubleHelper.get),
                runSpacing: const Param<double, num>(2, DoubleHelper.get),
                mainAxisAlignment: const Param('end', WrapAlignmentHelper.get),
                runAxisAlignment: const Param('end', WrapAlignmentHelper.get),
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
          miFactory: miFactory,
          childComponent: childComponent,
          searchable: searchable,
          emptyDisplayText: emptyDisplayText,
          layoutConfig: layoutConfig,
        )
      ],
    );
  }
}
