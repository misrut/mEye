import 'package:flutter/material.dart';
import 'LayoutType.dart';

export 'LayoutType.dart';

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    BoxConstraints constraints,
    LayoutType layout,
  ) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return builder(context, constraints, LayoutType.compact);
        }
        if (constraints.maxWidth < 840) {
          return builder(context, constraints, LayoutType.medium);
        }
        if (constraints.maxWidth < 1200) {
          return builder(context, constraints, LayoutType.expanded);
        }
        if (constraints.maxWidth < 1600) {
          return builder(context, constraints, LayoutType.large);
        }
        return builder(context, constraints, LayoutType.extraLarge);
      },
    );
  }
}
