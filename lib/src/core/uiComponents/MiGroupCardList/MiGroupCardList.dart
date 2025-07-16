import 'package:flutter/material.dart';

// Step 1.1: Update imports for the new pattern
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCard/MiGroupCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

// The MiGroupCardList class is updated to extend MiStatelessWidget.
class MiGroupCardList extends MiStatelessWidget {
  // Step 1.2: Update class properties to the new non-nullable Param pattern.
  final Param<List, String> listKey = const Param('listKey');
  final Param<String, String> innerListKey = const Param('innerListKey');
  final Param<double, num> spacing = const Param('spacing');
  final Param<double, num> innerSpacing = const Param('innerSpacing');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<String, String> title = const Param('title');
  final Param<String, String> titleColor = const Param('titleColor');
  final Param<double, num> titleSize = const Param('titleSize');
  final Param<List, List> buttons = const Param('buttons');
  final Param<Map, Map> childComponent = const Param('childComponent');

  // Step 1.3: Add static componentName and its getter.
  static const String componentName = 'groupCardList';

  @override
  String get getComponentName => componentName;

  // Step 1.4: Update constructors to the new pattern.
  const MiGroupCardList({
    super.key,
    required super.componentConfig,
  });

  const MiGroupCardList.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiGroupCardList.internal({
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
    String? innerListKey,
    double? spacing,
    double? innerSpacing,
    bool? searchable,
    String? title,
    String? titleColor,
    num? titleSize,
    List? buttons,
    Map? childComponent,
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
              'innerListKey': innerListKey,
              'spacing': spacing,
              'innerSpacing': innerSpacing,
              'searchable': searchable,
              'title': title,
              'titleColor': titleColor,
              'titleSize': titleSize,
              'buttons': buttons,
              'childComponent': childComponent,
            },
          ),
        );

  // Step 1.6: Update the buildWidget method.
  @override
  Widget buildWidget(BuildContext context) {
    final resolvedList = resolveParam(listKey);
    // The check for the required 'listKey' is updated.
    if (resolvedList == null) {
      return const SizedBox.shrink();
    }
    final resolvedSpacing = resolveParam(spacing) ?? 16;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: MediaQuery.of(context).size.height,
          // The cubit is now accessed from componentConfig.
          child: StreamBuilder(
            stream: componentConfig.cubit?.stream,
            builder: (context, snapshot) {
              return ListView.builder(
                physics: const ClampingScrollPhysics(),
                itemCount: resolvedList.length,
                itemBuilder: (context, index) {
                  // The search logic remains the same.
                  if (resolveParam(searchable) == true &&
                      resolvedList[index]?['match'] == false) {
                    return const SizedBox.shrink();
                  }

                  // widgetArgs and the raw listKey string are retrieved from the new sources.
                  final Map newWidgetArgs = DataUtil.updateWidgetArgs(
                      componentConfig.widgetArgs,
                      [getRawValue(listKey)!, '\${[$index]}']);

                  return Padding(
                    padding: EdgeInsets.only(bottom: resolvedSpacing),
                    // Instantiate the child MiGroupCard using its .internal constructor,
                    // passing resolved values from this component's props.
                    // Params that depend on the list item data are resolved using newWidgetArgs.
                    child: MiGroupCard.internal(
                      cubit: componentConfig.cubit,
                      widgetArgs: newWidgetArgs,
                      listKey:
                          resolveParam(innerListKey, widgetArgs: newWidgetArgs),
                      spacing: resolveParam(innerSpacing),
                      searchable: resolveParam(searchable),
                      title: resolveParam(title, widgetArgs: newWidgetArgs),
                      titleColor:
                          resolveParam(titleColor, widgetArgs: newWidgetArgs),
                      titleSize:
                          resolveParam(titleSize, widgetArgs: newWidgetArgs),
                      buttons: resolveParam(buttons, widgetArgs: newWidgetArgs),
                      childComponent: resolveParam(childComponent,
                          widgetArgs: newWidgetArgs),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
