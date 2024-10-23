import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiCondition/MiCondition.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

class MiColumn extends MiStatelessWidget {
  final Param<List, List>? children;
  final Param<double, num>? spacing;
  final Param<MainAxisAlignment, String>? mainAxisAlignment;
  final Param<CrossAxisAlignment, String>? crossAxisAlignment;
  final Param<String, String>? layoutConfig;

  const MiColumn({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.children,
    this.spacing,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.layoutConfig,
  });

  List<Widget> resolveChildren() {
    List<Widget> finalChildren = [];
    for (var child in resolveParam((children)) ?? []) {
      if (child != null && child is Widget) {
        if (child is MiCondition && child.isNull) {
          continue;
        }
        finalChildren.add(child);
      }
    }
    return finalChildren;
  }

  List<Widget>? applyPadding(List? children, double? spacing) {
    return children
        ?.map((e) => (e is Widget)
            ? Padding(
                padding: EdgeInsets.only(bottom: spacing ?? 20),
                child: e,
              )
            : const SizedBox.shrink())
        .toList();
  }

  @override
  Widget buildWidget(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints, layout) {
        var resolvedLayoutConfig = resolveParam(layoutConfig) ?? 'max';
        int crossAxisCount = ResponsiveBuilder.getCrossAxisCount(
            resolvedLayoutConfig, layout)[layout]!;
        if (crossAxisCount == 1) {
          return SizedBox(
            width: constraints.maxWidth,
            child: Column(
              mainAxisAlignment: resolveParam(
                    Param(
                      mainAxisAlignment?.value,
                      MainAxisAlignmentHelper.get,
                      mainAxisAlignment?.defaultValue,
                    ),
                  ) ??
                  MainAxisAlignment.start,
              crossAxisAlignment: resolveParam(
                    Param(
                      crossAxisAlignment?.value,
                      CrossAxisAlignmentHelper.get,
                      crossAxisAlignment?.defaultValue,
                    ),
                  ) ??
                  CrossAxisAlignment.start,
              children: applyPadding(
                    resolveChildren(),
                    resolveParam(spacing),
                  ) ??
                  [],
            ),
          );
        }
        var resolvedList = resolveChildren();
        return DynamicHeightGridView(
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          itemCount: resolvedList.length,
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: resolveParam(spacing) ?? 20,
          crossAxisSpacing: resolveParam(spacing) ?? 20,
          rowCrossAxisAlignment: resolveParam(
                Param(
                  crossAxisAlignment?.value,
                  CrossAxisAlignmentHelper.get,
                  crossAxisAlignment?.defaultValue,
                ),
              ) ??
              CrossAxisAlignment.start,
          builder: (context, index) {
            return resolvedList[index];
          },
        );
      },
    );
  }

  List<Widget> applyConstraint({
    required List<Widget> children,
    required double maxWidth,
    required int crossAxisCount,
    double? spacing,
  }) {
    if ((spacing ?? 0) > 0) {
      maxWidth = maxWidth - (spacing! * (crossAxisCount));
    }
    return children
        .map((e) => SizedBox(
              width: maxWidth / crossAxisCount,
              child: e,
            ))
        .toList();
  }
}
