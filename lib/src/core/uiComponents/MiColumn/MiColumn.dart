import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiCondition/MiCondition.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

class MiColumn extends MiStatelessWidget {
  final Param<List, List> children = const Param('children');
  final Param<double, num> spacing =
      const Param('spacing', helper: DoubleHelper.get, defaultValue: 20);
  final Param<MainAxisAlignment, String> mainAxisAlignment = const Param(
      'mainAxisAlignment',
      helper: MainAxisAlignmentHelper.get,
      defaultValue: "start");
  final Param<CrossAxisAlignment, String> crossAxisAlignment = const Param(
      'crossAxisAlignment',
      helper: CrossAxisAlignmentHelper.get,
      defaultValue: "start");
  final Param<String, String> layoutConfig = const Param('layoutConfig');

  static const String componentName = 'column';
  @override
  String get getComponentName => componentName;

  const MiColumn({
    super.key,
    required super.componentConfig,
  });

  const MiColumn.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  List<Widget> resolveChildren() {
    List<Widget> finalChildren = [];
    for (int i = 0; i < (resolveParam((children)) ?? []).length; i++) {
      dynamic child = resolveParam((children))?[i];
      if (child is Map) {
        Widget? builtChild = buildComponent(resolve(child));
        Map<String, dynamic>? resolvedChild = resolve(child);
        if (builtChild != null && resolvedChild != null) {
          if (resolvedChild['flexible'] == true) {
            finalChildren.add(Flexible(
              flex: resolvedChild['flex'] ?? 1, 
              child: builtChild,
            ));
          } else if (resolve(child)['expanded'] == true) {
            finalChildren.add(Expanded(
              flex: resolve(child)['flex'] ?? 1,
              child: builtChild,
            ));
          } else {
            finalChildren.add(builtChild);
          }
        }
      } else if (child is Widget) {
        if (child is MiCondition && child.isNull) {
          continue;
        }
        finalChildren.add(child);
      }
    }
    return finalChildren;
  }

  Widget? processChild(dynamic child, double? spacing) {
    if (child is Widget) {
      return Padding(
        padding: EdgeInsets.only(bottom: spacing ?? 20),
        child: child,
      );
    }
    return null;
  }

  List<Widget>? applyPadding(List? children, double? spacing) {
    List<Widget> finalChildren = [];
    if (children != null && children.isNotEmpty) {
      for (int i = 0; i < children.length - 1; i++) {
        Widget? processedChild = processChild(resolve(children[i]), spacing);
        if (processedChild != null) {
          finalChildren.add(processedChild);
        }
      }
      Widget? processedChild = processChild(resolve(children.last), 0);
      if (processedChild != null) {
        finalChildren.add(processedChild);
      }
    }
    return finalChildren;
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
              mainAxisAlignment:
                  resolveParam(mainAxisAlignment) ?? MainAxisAlignment.start,
              crossAxisAlignment:
                  resolveParam(crossAxisAlignment) ?? CrossAxisAlignment.start,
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
          rowCrossAxisAlignment:
              resolveParam(crossAxisAlignment) ?? CrossAxisAlignment.start,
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
