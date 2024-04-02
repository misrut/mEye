import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class BaseMessageCard extends MiStatelessWidget {
  final dynamic data;
  final BoxConstraints constraints;
  final bool active;

  const BaseMessageCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.data,
    required this.constraints,
    required this.active,
  });

  Color? get cardColor {
    if (active) {
      return resolveColor('lightAccent2');
    } else {
      return resolveColor('disabled');
    }
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return null;
  }
}
