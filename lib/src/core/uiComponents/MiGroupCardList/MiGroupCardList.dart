import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCard/MiGroupCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiGroupCardList extends MiStatelessWidget {
  final Param<List, String>? listKey;
  final Param<List, String>? innerListKey;
  final Param<double, num>? spacing;
  final Param<double, num>? innerSpacing;
  final Param<bool, bool>? searchable;
  final Param<String, String>? title;
  final Param<String, String>? titleColor;
  final Param<double, num>? titleSize;
  final Param<List, List>? buttons;
  final MiFactory? miFactory;
  final Param<Map<String, dynamic>, Map<String, dynamic>>? childComponent;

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
    required this.miFactory,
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
    MiFactory? miFactory,
    Map<String, dynamic>? childComponent,
  })  : listKey = Param(listKey),
        innerListKey = Param(innerListKey),
        spacing = Param(spacing, DoubleHelper.get),
        innerSpacing = Param(innerSpacing, DoubleHelper.get),
        searchable = Param(searchable),
        title = Param(title),
        titleColor = Param(titleColor),
        titleSize = Param(titleSize, DoubleHelper.get),
        buttons = Param(buttons),
        miFactory = cubit?.miFactory,
        childComponent = Param(childComponent),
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
    if (listKey == null || miFactory == null) {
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
                  Map<String, dynamic> newWidgetArgs =
                      DataUtil.updateWidgetArgs(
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
                      miFactory: miFactory,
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
