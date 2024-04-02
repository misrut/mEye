import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiListView extends MiStatelessWidget {
  final Param<List, String>? listKey;
  final Param<bool, bool>? searchable;
  final Param<double, num>? spacing;
  final MiFactory? miFactory;
  final Param<Map<String, dynamic>, Map<String, dynamic>>? childComponent;
  final Param<String, String>? emptyDisplayText;

  const MiListView({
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
    required this.searchable,
    required this.spacing,
    required this.miFactory,
    required this.childComponent,
    required this.emptyDisplayText,
  });

  MiListView.internal({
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
    bool? searchable,
    double? spacing,
    MiFactory? miFactory,
    Map<String, dynamic>? childComponent,
    String? emptyDisplayText,
  })  : listKey = Param(listKey),
        searchable = Param(searchable),
        spacing = Param(spacing, DoubleHelper.get),
        miFactory = cubit?.miFactory,
        childComponent = Param(childComponent),
        emptyDisplayText = Param(emptyDisplayText),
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
    var resolvedSpacing = resolveParam(spacing) ?? 16;
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        var resolvedList = resolveParam(listKey) ?? [];
        if (resolvedList.isEmpty) {
          return Center(
            child: Text(
              resolveParam(emptyDisplayText) ?? 'No items',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          itemCount: resolvedList.length,
          itemBuilder: (context, index) {
            if (resolveParam(searchable) == true &&
                resolvedList[index]?['match'] == false) {
              return const SizedBox.shrink();
            }
            Map<String, dynamic> newWidgetArgs = DataUtil.updateWidgetArgs(
                widgetArgs, [listKey?.value, '\${[$index]}']);
            Widget resolvedChildComponent = miFactory?.resolve(
                    resolveParam(childComponent, widgetArgs: newWidgetArgs),
                    newWidgetArgs) ??
                const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: resolvedSpacing),
              child: resolvedChildComponent,
            );
          },
        );
      },
    );
  }
}
