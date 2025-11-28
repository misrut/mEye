import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiTooltipButton extends MiStatelessWidget {
  final Param<dynamic, dynamic> action = const Param('actionName');
  final Param<dynamic, dynamic> helperText = const Param('helperText');
  final Param<double, num> fontSize =
      const Param('fontSize', helper: DoubleHelper.get);

  static const String componentName = 'tooltipButton';
  @override
  String get getComponentName => componentName;

  const MiTooltipButton({
    super.key,
    required super.componentConfig,
  });

  const MiTooltipButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiTooltipButton.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic action,
    dynamic helperText,
    num? fontSize,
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
              "actionName": action,
              "helperText": helperText,
              "fontSize": fontSize,
            },
          ),
        );

  @override
  Widget? buildWidget(BuildContext context) {
    var resolvedHelperText = resolveParam(helperText);
    var resolvedFontSize = resolveParam(fontSize);
    var resolvedAction = resolveParam(action);
    return GestureDetector(
      onTap: resolvedAction == null
          ? null
          : () {
              cubit?.invokeAction(
                action: resolvedAction,
                widgetArgs: widgetArgs,
              );
            },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(Icons.info, size: 14, color: resolveParam(color)),
          if (resolvedHelperText != null && resolvedHelperText is String)
            const SizedBox(width: 4),
          if (resolvedHelperText != null && resolvedHelperText is String)
            Flexible(
              child: Text(
                resolvedHelperText,
                style: TextStyle(fontSize: resolvedFontSize),
              ),
            )
        ],
      ),
    );
  }
}
