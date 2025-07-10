import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiBottomCard extends MiStatelessWidget {
  final Param<List, String> listKey = const Param('listKey');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<double, num> spacing = const Param('spacing', helper: DoubleHelper.get);
  final Param<Map, Map> childComponent = const Param('childComponent');
  final Param<String, String> emptyDisplayText = const Param('emptyDisplayText');
  final Param<String, String> layoutConfig = const Param('layoutConfig');
  static final DraggableScrollableController _scrollController =
      DraggableScrollableController();

  const MiBottomCard({
    super.key,
    required super.componentConfig,
  });

  static const String componentName = 'bottomCard';
  @override
  String get getComponentName => componentName;

  const MiBottomCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiBottomCard.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? listKey,
    bool? searchable,
    double? spacing,
    Map? childComponent,
    String? emptyDisplayText,
    String? layoutConfig,
  })  : super(
    componentConfig: ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: {
        "color": color,
        "width": width,
        "height": height,
        "padding": padding,
        "margin": margin,
        "alignment": alignment,
        "listKey": listKey,
        "searchable": searchable,
        "spacing": spacing,
        "childComponent": childComponent,
        "emptyDisplayText": emptyDisplayText,
        "layoutConfig": layoutConfig,
      },
    ),
  );

  @override
  Widget buildWidget(BuildContext context) {
    if (listKey == null) {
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
    Map? childComponent,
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
    Map newWidgetArgs =
        DataUtil.updateWidgetArgs(widgetArgs, [getRawValue(listKey) ?? '', '\${[$index]}']);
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
