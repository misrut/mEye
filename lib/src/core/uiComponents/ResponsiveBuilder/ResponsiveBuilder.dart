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

  static Map<LayoutType, int> getCrossAxisCount(
      String layoutConfig, LayoutType layout) {
    if (layoutConfig.isEmpty) {
      return {};
    }
    var config = [];
    if (layoutConfig == 'max') {
      config = [1];
    } else {
      config = layoutConfig.split('-').map((e) => int.parse(e)).toList(); // [1]
    }
    if (config.length == 5) {
      return {
        LayoutType.extraLarge: config[0],
        LayoutType.large: config[1],
        LayoutType.expanded: config[2],
        LayoutType.medium: config[3],
        LayoutType.compact: config[4],
      };
    }
    if (config.length == 3) {
      return {
        LayoutType.extraLarge: config[0],
        LayoutType.large: config[0],
        LayoutType.expanded: config[1],
        LayoutType.medium: config[2],
        LayoutType.compact: config[2],
      };
    }
    if (config.length == 2) {
      return {
        LayoutType.extraLarge: config[0],
        LayoutType.large: config[0],
        LayoutType.expanded: ((config[0] + config[1]) / 2).ceil(),
        LayoutType.medium: config[1],
        LayoutType.compact: config[1],
      };
    }
    if (config.length == 1) {
      return {
        LayoutType.extraLarge: config[0],
        LayoutType.large: config[0],
        LayoutType.expanded: config[0],
        LayoutType.medium: config[0],
        LayoutType.compact: config[0],
      };
    }
    return {
      LayoutType.extraLarge: 1,
      LayoutType.large: 1,
      LayoutType.expanded: 1,
      LayoutType.medium: 1,
      LayoutType.compact: 1,
    };
  }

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
