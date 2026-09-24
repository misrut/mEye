import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';

class MiCheckbox extends MiStatelessWidget {
  final Param<bool, dynamic> value = const Param('value');
  final Param<String, String> label = const Param('label');
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<dynamic, dynamic> actionName = const Param('actionName');
  final Param<double, num> borderRadius = const Param(
    'borderRadius',
    helper: DoubleHelper.get,
    defaultValue: 6.0,
  );
  final Param<Color, String> checkboxColor = const Param(
    'color',
    defaultValue: 'primary',
  );
  final Param<double, num> checkboxWidth = const Param(
    'width',
    helper: DoubleHelper.get,
    defaultValue: 24.0,
  );
  final Param<double, num> checkboxHeight = const Param(
    'height',
    helper: DoubleHelper.get,
    defaultValue: 24.0,
  );

  static const String componentName = 'checkbox';
  @override
  String get getComponentName => componentName;

  const MiCheckbox({
    super.key,
    required super.componentConfig,
  });

  const MiCheckbox.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiCheckbox.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic value,
    String? label,
    dynamic action,
    double? borderRadius,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              "color": color,
              "width": width,
              "height": height,
              "padding": padding,
              "margin": margin,
              "alignment": alignment,
              "value": value,
              "label": label,
              "action": action,
              "borderRadius": borderRadius,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    final rawKey = getRawValue(value);
    if (resolveParam(value) == null && rawKey != null) {
      cubit?.updateData(
        key: rawKey,
        value: false,
        widgetArgs: widgetArgs,
      );
    }

    final double resolvedWidth = resolveParam(checkboxWidth) ?? 24.0;
    final double resolvedHeight = resolveParam(checkboxHeight) ?? 24.0;
    final double resolvedBorderRadius = resolveParam(borderRadius) ?? 6.0;
    final Color resolvedColor = resolveParam(checkboxColor) ??
        resolveColor('primary') ??
        resolveColor('accent') ??
        Colors.black;
    final resolvedAction =
        resolveParam(action) ?? resolveParam(actionName);

    Widget checkbox = SizedBox(
      height: resolvedHeight,
      width: resolvedWidth,
      child: FittedBox(
        child: Checkbox(
          activeColor: resolvedColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(resolvedBorderRadius),
          ),
          value: resolveParam(value) ?? false,
          onChanged: (newValue) {
            if (newValue != null) {
              cubit?.invokeAction(
                action: [
                  if (rawKey != null)
                    {
                      "actionType": "updateData",
                      "key": rawKey,
                      "value": newValue,
                    },
                  if (resolvedAction != null) resolvedAction,
                ],
                widgetArgs: widgetArgs,
              );
            }
          },
        ),
      ),
    );

    if (resolveParam(label) == null) {
      return checkbox;
    }

    return GestureDetector(
      onTap: () {
        final currentVal = resolveParam(value) ?? false;
        cubit?.invokeAction(
          action: [
            if (rawKey != null)
              {
                "actionType": "updateData",
                "key": rawKey,
                "value": !currentVal,
              },
            if (resolvedAction != null) resolvedAction,
          ],
          widgetArgs: widgetArgs,
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          checkbox,
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              resolveParam(label) ?? "",
              softWrap: true,
              style: TextStyle(
                color: resolveColor('t1'),
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
