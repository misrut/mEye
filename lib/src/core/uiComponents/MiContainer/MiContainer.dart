import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiContainer extends MiStatelessWidget {
  final Param<Widget, Map> child = const Param('child', requiresBuild: true);
  final Param<double, num> borderRadius =
      const Param('borderRadius', helper: DoubleHelper.get);
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<double, num> borderWidth =
      const Param('borderWidth', helper: DoubleHelper.get);
  final Param<dynamic, dynamic> action = const Param('action');

  const MiContainer({
    super.key,
    required super.componentConfig,
  });

  static const String componentName = 'container';

  @override
  String get getComponentName => componentName;

  const MiContainer.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiContainer.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Widget? child,
    num? borderRadius,
    String? borderColor,
    num? borderWidth,
    dynamic action,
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
              "child": child,
              "borderRadius": borderRadius,
              "borderColor": borderColor,
              "borderWidth": borderWidth,
              "action": action,
            },
          ),
        );

  @override
  Widget build(BuildContext context) {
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
      child: Container(
        padding: resolveParam(padding),
        margin: resolveParam(margin),
        alignment: resolveParam(alignment),
        width: resolveParam(width),
        height: resolveParam(height),
        decoration: BoxDecoration(
          color: resolveParam(color),
          borderRadius: BorderRadius.circular(resolveParam(borderRadius) ?? 0),
          border: _buildBorder(context),
        ),
        child: resolveParam(child) ?? const SizedBox.shrink(),
      ),
    );
  }

  Border? _buildBorder(BuildContext context) {
    final width = resolveParam(borderWidth);
    final color = resolveParam(borderColor);
    if (width == null || width <= 0) return null;
    return Border.all(
      color: color ?? Theme.of(context).dividerColor,
      width: width,
    );
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return null;
  }
}
