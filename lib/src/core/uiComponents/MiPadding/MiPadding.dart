import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiPadding extends MiStatelessWidget {
  final Param<Widget, Map>? child;

  const MiPadding({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.child,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return Padding(
      padding: resolveParam(padding) ?? EdgeInsets.zero,
      child: resolveParam(child),
    );
  }
}
