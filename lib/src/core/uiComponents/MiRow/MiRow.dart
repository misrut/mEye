import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/helpers/WrapCrossAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiRow extends MiStatelessWidget {
  final Param<List, List> children =
      const Param('children', requiresBuild: true);
  final Param<dynamic, String> mainAxisAlignment =
      const Param('mainAxisAlignment', defaultValue: 'start');
  final Param<dynamic, String> crossAxisAlignment =
      const Param('crossAxisAlignment', defaultValue: 'center');
  final Param<WrapAlignment, String> runAxisAlignment = const Param(
      'runAxisAlignment',
      defaultValue: 'start',
      helper: WrapAlignmentHelper.get);
  final Param<double, num> spacing =
      const Param('spacing', defaultValue: 20, helper: DoubleHelper.get);
  final Param<double, num> runSpacing =
      const Param('runSpacing', defaultValue: 20, helper: DoubleHelper.get);
  final Param<bool, bool> wrap = const Param('wrap', defaultValue: false);
  final Param<bool, bool> flexibleChildren =
      const Param('flexibleChildren', defaultValue: false);

  static const String componentName = 'row';
  @override
  String get getComponentName => componentName;

  const MiRow({
    super.key,
    required super.componentConfig,
  });

  const MiRow.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiRow.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic children,
    dynamic mainAxisAlignment,
    dynamic crossAxisAlignment,
    dynamic runAxisAlignment,
    double? spacing,
    double? runSpacing,
    bool? wrap,
    bool? flexibleChildren,
  }) : super(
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
              "children": children,
              "mainAxisAlignment": mainAxisAlignment,
              "crossAxisAlignment": crossAxisAlignment,
              "runAxisAlignment": runAxisAlignment,
              "spacing": spacing,
              "runSpacing": runSpacing,
              "wrap": wrap,
              "flexibleChildren": flexibleChildren,
            },
          ),
        );

  List<Widget>? processChildrenOld(List? children, double? spacing) {
    List<Widget> paddedChildren = [];
    if (children != null) {
      for (int i = 0; i < children.length - 1; i++) {
        if (children[i] is Widget) {
          if (resolveParam(flexibleChildren) == true) {
            paddedChildren.add(Flexible(
              child: Padding(
                padding: EdgeInsets.only(right: spacing ?? 16),
                child: children[i],
              ),
            ));
          } else {
            paddedChildren.add(Padding(
              padding: EdgeInsets.only(right: spacing ?? 16),
              child: children[i],
            ));
          }
        }
      }
      if (resolveParam(flexibleChildren) == true) {
        paddedChildren.add(Flexible(
          child: children.last,
        ));
      } else {
        paddedChildren.add(children.last);
      }
    }
    return paddedChildren;
  }

  Widget? processChild(dynamic child, double? spacing) {
    if (child is Widget) {
      if (resolveParam(flexibleChildren) == true) {
        return Flexible(
          child: Padding(
            padding: EdgeInsets.only(right: spacing ?? 0),
            child: child,
          ),
        );
      }
      return Padding(
        padding: EdgeInsets.only(right: spacing ?? 0),
        child: child,
      );
    } else {
      Widget? resolvedChild = buildComponent(child);
      if (resolvedChild != null) {
        if (child['flexible'] == true ||
            resolveParam(flexibleChildren) == true) {
          return Flexible(
            flex: child['flex'] ?? 1,
            child: Padding(
              padding: EdgeInsets.only(right: spacing ?? 0),
              child: resolvedChild,
            ),
          );
        } else if (child['expanded'] == true) {
          return Expanded(
            flex: child['flex'] ?? 1,
            child: Padding(
              padding: EdgeInsets.only(right: spacing ?? 0),
              child: resolvedChild,
            ),
          );
        } else {
          return Padding(
            padding: EdgeInsets.only(right: spacing ?? 0),
            child: resolvedChild,
          );
        }
      }
    }
    return const SizedBox.shrink();
  }

  List<Widget>? processChildren(List? children, double? spacing) {
    List<Widget> paddedChildren = [];
    if (children != null) {
      for (int i = 0; i < children.length - 1; i++) {
        Widget? processedChild = processChild(resolve(children[i]), spacing);
        if (processedChild != null) {
          paddedChildren.add(processedChild);
        }
      }
      Widget? processedChild = processChild(resolve(children.last), 0);
      if (processedChild != null) {
        paddedChildren.add(processedChild);
      }
    }
    return paddedChildren;
  }

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        if (resolveParam(wrap) == false) {
          MainAxisAlignment resolvedMainAxisAlignment =
              MainAxisAlignmentHelper.get(
                      resolveParam(mainAxisAlignment) as String) ??
                  MainAxisAlignment.start;
          return Row(
            mainAxisAlignment: resolvedMainAxisAlignment,
            crossAxisAlignment: CrossAxisAlignmentHelper.get(
                    resolveParam(crossAxisAlignment) as String) ??
                CrossAxisAlignment.center,
            mainAxisSize:
                (resolvedMainAxisAlignment == MainAxisAlignment.spaceBetween) ||
                        (resolveParam(flexibleChildren) == true)
                    ? MainAxisSize.max
                    : MainAxisSize.min,
            children: processChildren(
                    resolve(getRawValue(children)), resolveParam(spacing)) ??
                [],
          );
        }
        return Wrap(
          alignment: WrapAlignmentHelper.get(
                  resolveParam(mainAxisAlignment) as String) ??
              WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignmentHelper.get(
                  resolveParam(crossAxisAlignment) as String) ??
              WrapCrossAlignment.center,
          runAlignment: resolveParam(runAxisAlignment) ?? WrapAlignment.start,
          spacing: resolveParam(spacing) ?? 20,
          runSpacing: resolveParam(runSpacing) ?? 20,
          children: resolveParam(children)?.whereType<Widget>().toList() ?? [],
        );
      },
    );
  }
}
