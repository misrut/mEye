import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiBottomCard extends MiStatelessWidget {
  final Param<List, String>? listKey;
  final Param<bool, bool>? searchable;
  final Param<double, num>? spacing;
  final MiFactory? miFactory;
  final Param<Map<String, dynamic>, Map<String, dynamic>>? childComponent;
  final Param<String, String>? emptyDisplayText;
  final Param<String, String>? layoutConfig;
  static final DraggableScrollableController _scrollController =
      DraggableScrollableController();
  const MiBottomCard({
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
    required this.layoutConfig,
  });

  MiBottomCard.internal({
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
    String? layoutConfig,
  })  : listKey = Param(listKey),
        searchable = Param(searchable),
        spacing = Param(spacing, DoubleHelper.get),
        miFactory = cubit?.miFactory,
        childComponent = Param(childComponent),
        emptyDisplayText = Param(emptyDisplayText),
        layoutConfig = Param(layoutConfig),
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
    return DraggableScrollableSheet(
      controller: _scrollController,
      minChildSize: 0.2,
      initialChildSize: 0.3,
      maxChildSize: 0.45,
      snap: false,
      builder: (BuildContext context, ScrollController scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            children: [
              _buildBottomCard(
                data: resolveParam(listKey),
                searchable: resolveParam(searchable),
                miFactory: miFactory,
                childComponent: resolveParam(childComponent),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomCard({
    List? data,
    bool? searchable,
    MiFactory? miFactory,
    Map<String, dynamic>? childComponent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: CustomTheme.bgColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(27),
        ),
      ),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
    Map<String, dynamic> newWidgetArgs =
        DataUtil.updateWidgetArgs(widgetArgs, [listKey?.value, '\${[$index]}']);
    Widget resolvedChildComponent = miFactory?.resolve(
            resolveParam(childComponent, widgetArgs: newWidgetArgs),
            newWidgetArgs) ??
        const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: resolvedSpacing),
      child: resolvedChildComponent,
    );
  }
}
