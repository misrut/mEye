import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiColumn extends MiStatelessWidget {
  final Param<List, List>? children;
  final Param<double, num>? spacing;
  final Param<MainAxisAlignment, String>? mainAxisAlignment;
  final Param<CrossAxisAlignment, String>? crossAxisAlignment;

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
  });

  List<Widget>? processChildren(List? children, double? spacing) {
    return children
        ?.map((e) => (e is Widget)
            ? Padding(
                padding: EdgeInsets.only(bottom: spacing ?? 16),
                child: e,
              )
            : const SizedBox.shrink())
        .toList();
  }

  @override
  Widget buildWidget(BuildContext context) {
    return Column(
      mainAxisAlignment:
          resolveParam(mainAxisAlignment) ?? MainAxisAlignment.start,
      crossAxisAlignment:
          resolveParam(crossAxisAlignment) ?? CrossAxisAlignment.start,
      children: processChildren(
            resolveParam(children),
            resolveParam(spacing),
          ) ??
          [],
    );
  }
}
