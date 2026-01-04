import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/WidgetHelperDeprecated.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';

@Deprecated(
    "Use the new MiStatelessWidget in MiStatelessWidget.dart instead. This class will be removed by the end of February 2025")
abstract class MiStatelessWidgetDeprecated extends StatelessWidget {
  final MiCubit? cubit;
  final Map? widgetArgs;
  final ParamDeprecated<EdgeInsets, List>? padding;
  final ParamDeprecated<EdgeInsets, List>? margin;
  final ParamDeprecated<Alignment, String>? alignment;
  final ParamDeprecated<Color, String>? color;
  final ParamDeprecated<double, num>? width;
  final ParamDeprecated<double, num>? height;

  String get componentName => 'statelessWidget';

  const MiStatelessWidgetDeprecated({
    super.key,
    required this.cubit,
    required this.widgetArgs,
    required this.padding,
    required this.margin,
    required this.alignment,
    required this.color,
    required this.width,
    required this.height,
  });

  dynamic get defaultThemeValues => WidgetHelper.defaultThemeValues(
        componentName: componentName,
        cubit: cubit,
      );

  Color? resolveColor(String? color) => WidgetHelper.resolveColor(
        color: color,
        cubit: cubit,
      );

  dynamic resolve(
    dynamic value, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolve(
        value: value,
        cubit: cubit,
        widgetArgs: widgetArgs ?? this.widgetArgs,
        root: root,
      );

  T? resolveParam<T, E>(
    ParamDeprecated<T, E>? param, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolveParam(
        param: param,
        cubit: cubit,
        widgetArgs: widgetArgs ?? this.widgetArgs,
        root: root,
      );

  String? resolveParamToString(
    ParamDeprecated? param, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolveParamToString(
        param: param,
        cubit: cubit,
        widgetArgs: widgetArgs ?? this.widgetArgs,
        root: root,
      );

  Widget? buildComponent(
    Map? componentConfig, [
    Map? widgetArgs,
  ]) =>
      WidgetHelper.buildComponent(
        componentConfig: componentConfig,
        cubit: cubit!,
        widgetArgs: widgetArgs ?? this.widgetArgs,
      );

  Widget? resolveComponent(
    dynamic componentConfig, [
    Map? widgetArgs,
  ]) =>
      WidgetHelper.resolveComponent(
        componentConfig: componentConfig,
        cubit: cubit!,
        widgetArgs: widgetArgs ?? this.widgetArgs,
      );

  bool get listenToStateChanges => true;

  @override
  Widget build(BuildContext context) {
    if (!listenToStateChanges) {
      return WidgetHelper.buildWidget(
        context: context,
        cubit: cubit,
        widgetArgs: widgetArgs,
        padding: padding,
        margin: margin,
        alignment: alignment,
        width: width,
        height: height,
        child: buildWidget(context) ?? const SizedBox.shrink(),
      );
    }
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        return WidgetHelper.buildWidget(
          context: context,
          cubit: cubit,
          widgetArgs: widgetArgs,
          padding: padding,
          margin: margin,
          alignment: alignment,
          width: width,
          height: height,
          child: buildWidget(context) ?? const SizedBox.shrink(),
        );
      },
    );
  }

  Widget? buildWidget(BuildContext context);
}
