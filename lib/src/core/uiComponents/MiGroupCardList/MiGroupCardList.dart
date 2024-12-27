import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCard/MiGroupCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiGroupCardList extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<List, String>? listKey;
  final ParamDeprecated<List, String>? innerListKey;
  final ParamDeprecated<double, num>? spacing;
  final ParamDeprecated<double, num>? innerSpacing;
  final ParamDeprecated<bool, bool>? searchable;
  final ParamDeprecated<String, String>? title;
  final ParamDeprecated<String, String>? titleColor;
  final ParamDeprecated<double, num>? titleSize;
  final ParamDeprecated<List, List>? buttons;
  final ParamDeprecated<Map, Map>? childComponent;

  const MiGroupCardList({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.listKey,
    required this.innerListKey,
    required this.spacing,
    required this.innerSpacing,
    required this.searchable,
    required this.title,
    required this.titleColor,
    required this.titleSize,
    required this.buttons,
    required this.childComponent,
  });

  MiGroupCardList.internal({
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
    double? innerSpacing,
    bool? searchable,
    String? title,
    String? titleColor,
    num? titleSize,
    List? buttons,
    Map? childComponent,
  })  : listKey = ParamDeprecated(listKey),
        innerListKey = ParamDeprecated(innerListKey),
        spacing = ParamDeprecated(spacing, DoubleHelper.get),
        innerSpacing = ParamDeprecated(innerSpacing, DoubleHelper.get),
        searchable = ParamDeprecated(searchable),
        title = ParamDeprecated(title),
        titleColor = ParamDeprecated(titleColor),
        titleSize = ParamDeprecated(titleSize, DoubleHelper.get),
        buttons = ParamDeprecated(buttons),
        childComponent = ParamDeprecated(childComponent),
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
    if (listKey == null) {
      return const SizedBox.shrink();
    }
    var resolvedSpacing = resolveParam(spacing) ?? 16;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: MediaQuery.of(context).size.height,
          child: StreamBuilder(
            stream: cubit?.stream,
            builder: (context, snapshot) {
              return ListView.builder(
                physics: const ClampingScrollPhysics(),
                itemCount: (resolveParam(listKey) ?? []).length,
                itemBuilder: (context, index) {
                  if (resolveParam(searchable) == true &&
                      resolveParam(listKey)?[index]?['match'] == false) {
                    return const SizedBox.shrink();
                  }
                  Map newWidgetArgs = DataUtil.updateWidgetArgs(
                      widgetArgs, [listKey?.value, '\${[$index]}']);
                  return Padding(
                    padding: EdgeInsets.only(bottom: resolvedSpacing),
                    child: MiGroupCard(
                      cubit: cubit,
                      widgetArgs: newWidgetArgs,
                      listKey: innerListKey,
                      spacing: innerSpacing,
                      searchable: searchable,
                      title: title,
                      titleColor: titleColor,
                      titleSize: titleSize,
                      buttons: buttons,
                      childComponent: childComponent,
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
