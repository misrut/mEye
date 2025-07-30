import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';

// Step 1.1: Update imports to use new base classes and models
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

// The MiHorizontalListView class is updated to extend MiStatelessWidget.
class MiHorizontalListView extends MiStatelessWidget {
  // Step 1.2: Update class properties to the new non-nullable Param pattern.
  final Param<List, String> listKey = const Param('listKey');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<double, num> spacing = const Param('spacing', defaultValue: 20.0);
  final Param<Map, Map> childComponent = const Param('childComponent');
  final Param<String, String> emptyDisplayText =
      const Param('emptyDisplayText', defaultValue: 'No Data');
  final Param<String, String> layoutConfig =
      const Param('layoutConfig', defaultValue: '3-1');
  final Param<double, num> listViewHeight =
      const Param('height', defaultValue: 200, helper: DoubleHelper.get);

  // Step 1.3: Add static componentName and its getter.
  static const String componentName = 'horizontalListView';

  @override
  String get getComponentName => componentName;

  // Step 1.4: Update the main constructor to accept ComponentConfig.
  const MiHorizontalListView({
    super.key,
    required super.componentConfig,
  });

  // Add the static builder constructor for MiFactory registration.
  const MiHorizontalListView.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  // Step 1.5: Update the internal constructor to use the new ComponentConfig pattern.
  MiHorizontalListView.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? listKey,
    bool? searchable,
    double? spacing,
    Map? childComponent,
    String? emptyDisplayText,
    String? layoutConfig,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              'color': color,
              'width': width,
              'height': height,
              'padding': padding,
              'margin': margin,
              'alignment': alignment,
              'listKey': listKey,
              'searchable': searchable,
              'spacing': spacing,
              'childComponent': childComponent,
              'emptyDisplayText': emptyDisplayText,
              'layoutConfig': layoutConfig,
            },
          ),
        );

  // Step 1.6: Update the buildWidget method.
  @override
  Widget buildWidget(BuildContext context) {
    // The check for the required 'listKey' is updated to use resolveParam.
    // if (resolveParam(listKey) == null) {
    //   return const SizedBox.shrink();
    // }
    return StreamBuilder(
      // The cubit is now accessed from the componentConfig.
      stream: componentConfig.cubit?.stream,
      builder: (context, snapshot) {
        final resolvedList = resolveParam(listKey) ?? [];
        if (resolvedList.isEmpty) {
          return Center(
            child: Text(
              resolveParam(emptyDisplayText)!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }
        return ResponsiveBuilder(
          builder: (context, constraints, layout) {
            final resolvedLayoutConfig = resolveParam(layoutConfig);
            final int crossAxisCount = ResponsiveBuilder.getCrossAxisCount(
                    resolvedLayoutConfig!, layout)[layout] ??
                1;

            if (crossAxisCount == 1) {
              return SizedBox(
                height: resolveParam(listViewHeight),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  itemCount: resolvedList.length,
                  itemBuilder: (context, index) {
                    return itemBuilder(context, index, resolvedList);
                  },
                ),
              );
            }

            // For grid layout, use SingleChildScrollView with Row for horizontal scrolling
            return SizedBox(
              height: resolveParam(listViewHeight),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                child: Row(
                  children: List.generate(resolvedList.length, (index) {
                    return itemBuilder(context, index, resolvedList);
                  }),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // The helper itemBuilder is updated to get its data from the componentConfig.
  Widget itemBuilder(BuildContext context, int index, List resolvedList) {
    if (resolveParam(searchable) == true &&
        resolvedList[index]?['match'] == false) {
      return const SizedBox.shrink();
    }
    final resolvedSpacing = resolveParam(spacing)!;

    // widgetArgs and the raw listKey string are retrieved from the new sources.
    final Map newWidgetArgs = DataUtil.updateWidgetArgs(
        componentConfig.widgetArgs, [getRawValue(listKey)!, '\${[$index]}']);

    final Widget resolvedChildComponent = buildComponent(
            resolveParam(childComponent, widgetArgs: newWidgetArgs) ?? {},
            newWidgetArgs) ??
        const SizedBox.shrink();

    if (resolvedChildComponent is SizedBox &&
        resolvedChildComponent.child == null) {
      return resolvedChildComponent;
    }
    return Padding(
      padding: EdgeInsets.only(right: resolvedSpacing),
      child: resolvedChildComponent,
    );
  }
}
