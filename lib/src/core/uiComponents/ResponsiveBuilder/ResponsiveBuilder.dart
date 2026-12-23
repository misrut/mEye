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
        return builder(
            context, constraints, getLayoutType(constraints.maxWidth));
      },
    );
  }

  /// Minimum height needed before a permanent side nav is worth the vertical
  /// space it costs. A phone in landscape is wide enough to look like a tablet
  /// (~932px) but is only ~430px tall, so width alone must not decide this.
  static const double minPermanentSidebarHeight = 600;

  /// Whether [size] has room for a permanent side nav rather than a modal
  /// drawer. Single source of truth: page layouts use it to place the nav, and
  /// the drawer menu button uses its inverse to decide whether to render, so
  /// the two can never disagree and strand the user with no way to open it.
  static bool hasRoomForPermanentSidebar(Size size) =>
      getLayoutType(size.width) != LayoutType.compact &&
      size.height >= minPermanentSidebarHeight;

  static LayoutType getLayoutType(double width) {
    if (width < 600) {
      return LayoutType.compact;
    }
    if (width < 840) {
      return LayoutType.medium;
    }
    if (width < 1200) {
      return LayoutType.expanded;
    }
    if (width < 1600) {
      return LayoutType.large;
    }
    return LayoutType.extraLarge;
  }
}
