import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiSpacing extends MiStatelessWidgetDeprecated {
  const MiSpacing({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return const SizedBox();
  }
}
