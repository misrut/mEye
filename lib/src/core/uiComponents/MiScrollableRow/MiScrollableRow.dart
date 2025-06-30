import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';

// Import the MiRow component so we can extend it.
// Make sure the path is correct for your project structure

/// A widget that arranges its children in a horizontal array that can be scrolled.
///
/// MiScrollableRow extends MiRow, inheriting all its properties like `children`,
/// `mainAxisAlignment`, `crossAxisAlignment`, and `spacing`. It then wraps the
/// resulting Row in a `SingleChildScrollView` to make it horizontally scrollable.
///
/// Note: Properties specific to wrapping, such as `wrap`, `runAxisAlignment`,
/// and `runSpacing`, are inherited but have no effect, as this component
/// never wraps its children.
class MiScrollableRow extends MiRow {
  // Step 1: Define a new, unique component name.
  static const String componentName = 'scrollableRow';

  @override
  String get getComponentName => componentName;

  // Step 2: Create constructors that simply call the parent (MiRow) constructors.
  const MiScrollableRow({
    super.key,
    required super.componentConfig,
  });

  const MiScrollableRow.builder(ComponentConfig componentConfig, {super.key})
      // Use super.builder to call the corresponding constructor in MiRow
      : super.builder(componentConfig);

  // The internal constructor is also forwarded to the parent.
  MiScrollableRow.internal({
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
    double? spacing,
    bool? flexibleChildren,
  }) : super.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          padding: padding,
          margin: margin,
          alignment: alignment,
          color: color,
          width: width,
          height: height,
          children: children,
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: crossAxisAlignment,
          spacing: spacing,
          flexibleChildren: flexibleChildren,
          // We explicitly set wrap to false and ignore run-related properties
          // as they are not applicable for a non-wrapping scrollable row.
          wrap: false,
          runAxisAlignment: null,
          runSpacing: null,
        );

  // Step 3: Override the buildWidget method to add scrolling functionality.
  @override
  Widget buildWidget(BuildContext context) {
    // We still use a StreamBuilder to react to state changes, inherited from MiStatelessWidget.
    return StreamBuilder(
      stream: componentConfig.cubit?.stream,
      builder: (context, snapshot) {
        // Resolve parameters using the `resolveParam` method inherited from MiStatelessWidget.
        // These parameters are defined in the parent MiRow class.
        final resolvedChildren = resolveParam(children);

        // Build the inner Row widget using the same logic as MiRow.
        // The `processChildren` helper method is also inherited from MiRow.
        final rowWidget = Row(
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

        // Step 4: Wrap the Row in a SingleChildScrollView.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: rowWidget,
        );
      },
    );
  }
}
