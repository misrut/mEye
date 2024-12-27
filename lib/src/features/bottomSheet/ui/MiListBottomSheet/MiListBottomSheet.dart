import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheet.dart';

class MiListBottomSheet extends IMiBottomSheet {
  final ParamDeprecated<List, String>? listKey;
  final ParamDeprecated<bool, bool>? searchable;
  final ParamDeprecated<double, num>? spacing;
  final ParamDeprecated<String, String>? emptyDisplayText;
  final ParamDeprecated<String, String>? layoutConfig;

  const MiListBottomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.childComponent,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.listKey,
    required this.searchable,
    required this.spacing,
    required this.emptyDisplayText,
    required this.layoutConfig,
  });

  MiListBottomSheet.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? childComponent,
    String? listKey,
    bool? searchable,
    double? spacing,
    String? emptyDisplayText,
    String? layoutConfig,
  })  : listKey = ParamDeprecated(listKey),
        searchable = ParamDeprecated(searchable),
        spacing = ParamDeprecated(spacing, DoubleHelper.get),
        emptyDisplayText = ParamDeprecated(emptyDisplayText),
        layoutConfig = ParamDeprecated(layoutConfig),
        super(
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          childComponent: ParamDeprecated(childComponent),
        );

  @override
  Widget buildWidget(BuildContext context) {
    if (listKey == null) {
      return const SizedBox.shrink();
    }
    return Container(
      height: resolveParam(height) ?? 300,
      width: resolveParam(width) ?? double.infinity,
      padding:
          resolveParam(padding) ?? const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: resolveParam(color) ?? resolveColor('bgColor'),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: StreamBuilder(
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
          return ResponsiveBuilder(
            builder: (context, constraints, layout) {
              var resolvedLayoutConfig = resolveParam(layoutConfig) ?? '3-1';
              int crossAxisCount = ResponsiveBuilder.getCrossAxisCount(
                      resolvedLayoutConfig, layout)[layout] ??
                  1;
              if (crossAxisCount == 1) {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: resolvedList.length,
                  itemBuilder: (context, index) {
                    return itemBuilder(context, index, resolvedList);
                  },
                );
              }
              return DynamicHeightGridView(
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                itemCount: resolvedList.length,
                crossAxisCount: crossAxisCount,
                // mainAxisSpacing: resolveParam(spacing) ?? 16,
                crossAxisSpacing: resolveParam(spacing) ?? 20,
                builder: (context, index) {
                  return itemBuilder(context, index, resolvedList);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget itemBuilder(BuildContext context, int index, List resolvedList) {
    if (resolveParam(searchable) == true &&
        resolvedList[index]?['match'] == false) {
      return const SizedBox.shrink();
    }
    var resolvedSpacing = resolveParam(spacing) ?? 20;
    Map newWidgetArgs =
        DataUtil.updateWidgetArgs(widgetArgs, [listKey?.value, '\${[$index]}']);
    Widget resolvedChildComponent = buildComponent(
            resolveParam(childComponent, widgetArgs: newWidgetArgs) ?? {},
            newWidgetArgs) ??
        const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: resolvedSpacing),
      child: resolvedChildComponent,
    );
  }
}
