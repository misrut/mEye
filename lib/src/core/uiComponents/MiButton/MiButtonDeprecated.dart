import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiPadding/MiPadding.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<dynamic, String>? action;
  final ParamDeprecated<Widget, dynamic>? label;
  final ParamDeprecated<Widget, dynamic>? icon;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<bool, bool>? large;
  final ParamDeprecated<Color, String>? borderColor;

  const MiButton({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.action,
    required this.label,
    required this.icon,
    required this.borderRadius,
    required this.large,
    required this.borderColor,
  });

  MiButton.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? action,
    Widget? label,
    Widget? icon,
    double? borderRadius,
    bool? large,
    String? borderColor,
  })  : action = ParamDeprecated(action),
        label = ParamDeprecated(label),
        icon = ParamDeprecated(icon),
        borderRadius = ParamDeprecated(borderRadius),
        large = ParamDeprecated(large),
        borderColor = ParamDeprecated(borderColor),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  Widget? processedLabel({
    ParamDeprecated<Widget, dynamic>? label,
    ParamDeprecated<Widget, dynamic>? icon,
  }) {
    Widget? resolvedLabel = resolveParam(label);
    Widget? resolvedIcon = resolveParam(icon);
    if (resolvedLabel != null && resolvedIcon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize:
            resolveParam(large) == true ? MainAxisSize.max : MainAxisSize.min,
        children: [
          resolvedIcon,
          const SizedBox(width: 6),
          resolvedLabel,
        ],
      );
    }
    if (resolvedLabel != null) {
      return resolvedLabel;
    }
    if (resolvedIcon != null) {
      return resolvedIcon;
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedAction = resolveParam(action);
    return GestureDetector(
      onTap: resolvedAction == null
          ? null
          : () {
              cubit?.invokeAction(
                action: resolveParam(action),
                widgetArgs: widgetArgs,
              );
            },
      child: Container(
        decoration: BoxDecoration(
          color: resolveParam(color) ?? resolveColor('accent'),
          borderRadius: BorderRadius.circular(resolveParam(borderRadius) ?? 80),
          border: Border.all(
            color: resolveParam(borderColor) ?? Colors.transparent,
          ),
        ),
        child: MiPadding(
          padding: padding,
          child: ParamDeprecated(processedLabel(label: label, icon: icon)),
        ),
      ),
    );
  }
}
