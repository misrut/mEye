import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/WidgetHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';

abstract class MiStatelessWidget extends StatelessWidget {
  final ComponentConfig componentConfig;
  final Param<EdgeInsets, List> padding =
      const Param('padding', helper: EdgeInsetsHelper.get);
  final Param<EdgeInsets, List> margin =
      const Param('margin', helper: EdgeInsetsHelper.get);
  final Param<Alignment, String> alignment =
      const Param('alignment', helper: AlignmentHelper.get);
  final Param<Color, String> color = const Param('color');
  final Param<double, num> width =
      const Param('width', helper: DoubleHelper.get);
  final Param<double, num> height =
      const Param('height', helper: DoubleHelper.get);

  static const String componentName = 'statelessWidget';
  String get getComponentName => componentName;

  const MiStatelessWidget({
    super.key,
    required this.componentConfig,
  });

  MiCubit? get cubit => componentConfig.cubit;
  Map? get widgetArgs => componentConfig.widgetArgs;

  dynamic get defaultThemeValues => WidgetHelper.defaultThemeValues(
        componentName: getComponentName,
        cubit: cubit,
      );

  E? getRawValue<T, E>(
    Param<T, E> param,
  ) =>
      WidgetHelper.getRawValue(
        param: param,
        componentConfig: componentConfig,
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
    Param<T, E> param, {
    Map? widgetArgs,
    bool root = false,
    E? priorityDefaultValue,
  }) =>
      WidgetHelper.resolveParam(
        param: param,
        componentConfig: componentConfig,
        widgetArgs: widgetArgs ?? this.widgetArgs,
        root: root,
        componentName: getComponentName,
        priorityDefaultValue: priorityDefaultValue,
      );

  String? resolveParamToString(
    Param param, {
    bool root = false,
    Map? widgetArgs,
    String? priorityDefaultValue,
  }) =>
      WidgetHelper.resolveParamToString(
        param: param,
        componentConfig: componentConfig,
        widgetArgs: widgetArgs ?? this.widgetArgs,
        root: root,
        componentName: getComponentName,
        priorityDefaultValue: priorityDefaultValue,
      );

  Widget? buildComponent(
    Map? componentConfig, [
    Map? widgetArgs,
  ]) =>
      WidgetHelper.buildComponent(
        config: componentConfig,
        cubit: cubit!,
        widgetArgs: widgetArgs ?? this.widgetArgs,
      );

  dynamic resolveComponent(
    dynamic componentConfig, [
    Map? widgetArgs,
  ]) =>
      WidgetHelper.resolveComponent(
        config: componentConfig,
        cubit: cubit!,
        widgetArgs: widgetArgs ?? this.widgetArgs,
      );

  bool get listenToStateChanges => true;

  @override
  Widget build(BuildContext context) {
    if (!listenToStateChanges) {
      return WidgetHelper.buildWidget(
        context: context,
        componentConfig: componentConfig,
        padding: padding,
        margin: margin,
        alignment: alignment,
        width: width,
        height: height,
        child: buildWidget(context) ?? const SizedBox.shrink(),
        componentName: getComponentName,
      );
    }
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        return WidgetHelper.buildWidget(
          context: context,
          componentConfig: componentConfig,
          padding: padding,
          margin: margin,
          alignment: alignment,
          width: width,
          height: height,
          child: buildWidget(context) ?? const SizedBox.shrink(),
          componentName: getComponentName,
        );
      },
    );
  }

  Widget? buildWidget(BuildContext context);
}
