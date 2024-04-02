import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/helpers/WrapCrossAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiRow extends MiStatelessWidget {
  final Param<List, List>? children;
  final Param<dynamic, String>? mainAxisAlignment;
  final Param<dynamic, String>? crossAxisAlignment;
  final Param<WrapAlignment, String>? runAxisAlignment;
  final Param<double, num>? spacing;
  final Param<double, num>? runSpacing;
  final Param<bool, bool>? wrap;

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
  });

  List<Widget>? processChildren(List? children, double? spacing) {
    return children
        ?.map((e) => (e is Widget)
            ? Padding(
                padding: EdgeInsets.only(right: spacing ?? 16),
                child: e,
              )
            : const SizedBox.shrink())
        .toList();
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
            children:
                resolveParam(children)?.whereType<Widget>().toList() ?? [],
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
          runAlignment:
              resolveParam(runAxisAlignment) ?? WrapAlignment.start,
          spacing: resolveParam(spacing) ?? 0,
          runSpacing: resolveParam(runSpacing) ?? 0,
          children: resolveParam(children)?.whereType<Widget>().toList() ?? [],
        );
      },
    );
  }
}
