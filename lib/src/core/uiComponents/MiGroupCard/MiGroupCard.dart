import 'package:flutter/material.dart';

// Step 1.1: Update imports for the new pattern
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/TextHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:meye/src/core/uiComponents/MiLockedOverlay/MiLockedOverlay.dart';
import 'package:meye/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';

// The MiGroupCard class is updated to extend MiStatelessWidget.
class MiGroupCard extends MiStatelessWidget {
  // Step 1.2: Update class properties to the new non-nullable Param pattern.
  final Param<List, String> listKey = const Param('listKey');
  final Param<double, num> spacing = const Param('spacing');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<String, String> title = const Param('title');
  final Param<String, String> titleColor =
      const Param('titleColor', defaultValue: 't1');
  final Param<double, num> titleSize =
      const Param('titleSize', defaultValue: 24, helper: DoubleHelper.get);
  final Param<List, List> buttons = const Param('buttons');
  final Param<Map, Map> childComponent = const Param('childComponent');
  final Param<String, String> emptyDisplayText =
      const Param('emptyDisplayText');
  final Param<String, String> layoutConfig = const Param('layoutConfig');
  final Param<String, String> titleStyle = const Param('titleStyle');
  final Param<int, int> titleWeight = const Param(
    'titleWeight',
    defaultValue: 800,
  );
  final Param<String, String> titleCasing = const Param('titleCasing');
  final Param<dynamic, dynamic> locked = const Param('locked');
  final Param<dynamic, dynamic> lockedAction = const Param('lockedAction');
  // Step 1.3: Add static componentName and its getter.
  static const String componentName = 'groupCard';

  @override
  String get getComponentName => componentName;

  // Step 1.4: Update the main constructor to accept ComponentConfig.
  const MiGroupCard({
    super.key,
    required super.componentConfig,
  });

  // Add the static builder constructor for MiFactory registration.
  const MiGroupCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // Step 1.5: Update the internal constructor to use the new ComponentConfig pattern.
  MiGroupCard.internal({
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
    double? spacing,
    bool? searchable,
    String? title,
    String? titleColor,
    num? titleSize,
    List? buttons,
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
              'spacing': spacing,
              'searchable': searchable,
              'title': title,
              'titleColor': titleColor,
              'titleSize': titleSize,
              'buttons': buttons,
              'childComponent': childComponent,
              'emptyDisplayText': emptyDisplayText,
              'layoutConfig': layoutConfig,
            },
          ),
        );

  // Step 1.6: Update the buildWidget method.
  @override
  Widget buildWidget(BuildContext context) {
    // Check for the presence of the essential 'listKey' parameter.
    // if (resolveParam(listKey) == null) {
    //   return const SizedBox.shrink();
    // }

    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: MiText.internal(
                  cubit: componentConfig.cubit,
                  widgetArgs: componentConfig.widgetArgs,
                  text: resolveParam(title),
                  color: resolveParam(titleColor),
                  size: resolveParam(
                    titleSize,
                    priorityDefaultValue: TextHelper.getSizeFromStyle(
                        resolveParam(titleStyle), componentConfig.cubit),
                  ),
                  weight: resolveParam(
                    titleWeight,
                    priorityDefaultValue: TextHelper.getWeightFromStyle(
                        resolveParam(titleStyle), componentConfig.cubit),
                  ),
                  maxLines: 2,
                  style: resolveParam(titleStyle),
                  casing: resolveParam(titleCasing),
                ),
              ),
              // Assuming MiRow is refactored, it's called via its internal constructor,
              // passing resolved or new values into a new ComponentConfig.
              MiRow.internal(
                cubit: componentConfig.cubit,
                widgetArgs: componentConfig.widgetArgs,
                children: resolveParam(buttons),
                spacing: 12,
                runSpacing: 2,
                mainAxisAlignment: 'end',
                runAxisAlignment: 'end',
              )
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Assuming MiListView is refactored, the entire ComponentConfig is passed down,
        // as MiGroupCard acts as a wrapper and shares its configuration.
        MiListView(
          componentConfig: componentConfig,
        )
      ],
    );
    if (resolveParam(locked) != true) return content;
    final resolvedLockedAction = resolveParam(lockedAction);
    return MiLockedOverlay.card(
      child: content,
      onLockedTap: resolvedLockedAction == null
          ? null
          : () {
              cubit?.invokeAction(
                action: resolvedLockedAction,
                widgetArgs: widgetArgs,
              );
            },
      iconColor: resolveColor('onSurface'),
    );
  }
}
