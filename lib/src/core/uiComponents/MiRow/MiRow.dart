import 'package:flutter/material.dart';

// Step 1.1: Update imports
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/WrapAlignment.dart';
import 'package:misrut_core/src/core/helpers/WrapCrossAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

// The MiRow class is updated to extend MiStatelessWidget.
class MiRow extends MiStatelessWidget {
  // Step 1.2: Update class properties to the new non-nullable Param pattern.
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
      const Param('spacing', defaultValue: 0.0, helper: DoubleHelper.get);
  final Param<double, num> runSpacing =
      const Param('runSpacing', defaultValue: 0.0);
  final Param<bool, bool> wrap = const Param('wrap', defaultValue: false);
  final Param<bool, bool> flexibleChildren = const Param('flexibleChildren');

  // Step 1.3: Add static componentName and its getter.
  static const String componentName = 'row';

  @override
  String get getComponentName => componentName;

  // Step 1.4: Update constructors to the new pattern.
  const MiRow({
    super.key,
    required super.componentConfig,
  });

  const MiRow.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // Add the internal constructor for convenience.
  MiRow.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    List? padding,
    List? margin,
    String? alignment,
    String? color,
    num? width,
    num? height,
    List? children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    String? runAxisAlignment,
    double? spacing,
    double? runSpacing,
    bool? wrap,
    bool? flexibleChildren,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              'padding': padding,
              'margin': margin,
              'alignment': alignment,
              'color': color,
              'width': width,
              'height': height,
              'children': children,
              'mainAxisAlignment': mainAxisAlignment,
              'crossAxisAlignment': crossAxisAlignment,
              'runAxisAlignment': runAxisAlignment,
              'spacing': spacing,
              'runSpacing': runSpacing,
              'wrap': wrap,
              'flexibleChildren': flexibleChildren,
            },
          ),
        );

  // The helper method remains, as its internal logic is still valid.
  List<Widget>? processChildren(List? children, double? spacing) {
    if (children == null || children.isEmpty) {
      return [];
    }

    List<Widget> paddedChildren = [];
    // Loop up to the second to last element to add padding
    for (int i = 0; i < children.length - 1; i++) {
      final childWidget =
          children[i] is Widget ? children[i] : const SizedBox.shrink();
      final paddedChild = Padding(
        padding: EdgeInsets.only(right: spacing ?? 16),
        child: childWidget,
      );
      paddedChildren.add(resolveParam(flexibleChildren) == true
          ? Flexible(child: paddedChild)
          : paddedChild);
    }

    // Add the last child without padding
    final lastChildWidget =
        children.last is Widget ? children.last : const SizedBox.shrink();
    paddedChildren.add(resolveParam(flexibleChildren) == true
        ? Flexible(child: lastChildWidget)
        : lastChildWidget);

    return paddedChildren;
  }

  // Step 1.6: Update the buildWidget method.
  @override
  Widget buildWidget(BuildContext context) {
    // The cubit is now accessed from componentConfig.
    return StreamBuilder(
      stream: componentConfig.cubit?.stream,
      builder: (context, snapshot) {
        final resolvedChildren = resolveParam(children);

        // Logic for choosing Row vs. Wrap remains.
        if (resolveParam(wrap) == false) {
          return Row(
            // Parameter resolution is simplified by applying the helper after resolving the raw value.
            mainAxisAlignment: MainAxisAlignmentHelper.get(
                    resolveParam(mainAxisAlignment) as String) ??
                MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignmentHelper.get(
                    resolveParam(crossAxisAlignment) as String) ??
                CrossAxisAlignment.center,
            mainAxisSize: resolveParam(flexibleChildren) == true
                ? MainAxisSize.max
                : MainAxisSize.min,
            children:
                processChildren(resolvedChildren, resolveParam(spacing)) ?? [],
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
          spacing: resolveParam(spacing)!,
          runSpacing: resolveParam(runSpacing)!,
          children: resolvedChildren?.whereType<Widget>().toList() ?? [],
        );
      },
    );
  }
}
