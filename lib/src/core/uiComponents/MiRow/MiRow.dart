import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/helpers/WrapCrossAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiRow extends MiStatelessWidget {
  final Param<List, List>? children;
  final Param<dynamic, String>? mainAxisAlignment;
  final Param<dynamic, String>? crossAxisAlignment;
  final Param<WrapAlignment, String>? runAxisAlignment;
  final Param<double, num>? spacing;
  final Param<double, num>? runSpacing;
  final Param<bool, bool>? wrap;
  final Param<bool, bool>? flexibleChildren;

  const MiRow({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.children,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.runAxisAlignment,
    this.spacing,
    this.runSpacing,
    this.wrap,
    this.flexibleChildren,
  });

  List<Widget>? processChildren(List? children, double? spacing) {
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

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        if (resolveParam(wrap) == false) {
          return Row(
            mainAxisAlignment: resolveParam(Param(
                  mainAxisAlignment?.value,
                  MainAxisAlignmentHelper.get,
                  mainAxisAlignment?.defaultValue,
                )) ??
                MainAxisAlignment.start,
            crossAxisAlignment: resolveParam(Param(
                  crossAxisAlignment?.value,
                  CrossAxisAlignmentHelper.get,
                  crossAxisAlignment?.defaultValue,
                )) ??
                CrossAxisAlignment.center,
            mainAxisSize: resolveParam(flexibleChildren) == true
                ? MainAxisSize.max
                : MainAxisSize.min,
            children: processChildren(
                    resolveParam(children), resolveParam(spacing)) ??
                [],
          );
        }
        return Wrap(
          alignment: resolveParam(Param(
                mainAxisAlignment?.value,
                WrapAlignmentHelper.get,
                mainAxisAlignment?.defaultValue,
              )) ??
              WrapAlignment.start,
          crossAxisAlignment: resolveParam(Param(
                crossAxisAlignment?.value,
                WrapCrossAlignmentHelper.get,
                crossAxisAlignment?.defaultValue,
              )) ??
              WrapCrossAlignment.center,
          runAlignment: resolveParam(runAxisAlignment) ?? WrapAlignment.start,
          spacing: resolveParam(spacing) ?? 0,
          runSpacing: resolveParam(runSpacing) ?? 0,
          children: resolveParam(children)?.whereType<Widget>().toList() ?? [],
        );
      },
    );
  }
}
