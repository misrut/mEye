import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/helpers/WidgetHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';

abstract class MiStatefulWidget extends StatefulWidget {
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

  static const String componentName = 'statefulWidget';
  String get getComponentName => componentName;

  const MiStatefulWidget({
    super.key,
    required this.componentConfig,
  });

  MiCubit? get cubit => componentConfig.cubit;
  Map? get widgetArgs => componentConfig.widgetArgs;
}

abstract class MiWidgetState<W extends MiStatefulWidget> extends State<W> {
  MiCubit? get cubit => widget.componentConfig.cubit;
  Map? get widgetArgs => widget.componentConfig.widgetArgs;

  dynamic get defaultThemeValues => WidgetHelper.defaultThemeValues(
        componentName: widget.getComponentName,
        cubit: widget.cubit,
      );

  Color? resolveColor(String? color) => WidgetHelper.resolveColor(
        color: color,
        cubit: widget.cubit,
      );

  E? getRawValue<T, E>(
    Param<T, E> param,
  ) =>
      WidgetHelper.getRawValue(
        param: param,
        componentConfig: widget.componentConfig,
      );

  dynamic resolve(
    dynamic value, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolve(
        value: value,
        cubit: widget.cubit,
        widgetArgs: widgetArgs ?? widget.widgetArgs,
        root: root,
      );

  T? resolveParam<T, E>(
    Param<T, E> param, {
    bool root = false,
    Map? widgetArgs,
    E? priorityDefaultValue,
  }) =>
      WidgetHelper.resolveParam(
        param: param,
        componentConfig: widget.componentConfig,
        widgetArgs: widgetArgs ?? widget.widgetArgs,
        root: root,
        componentName: widget.getComponentName,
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
        componentConfig: widget.componentConfig,
        widgetArgs: widgetArgs ?? widget.widgetArgs,
        root: root,
        componentName: widget.getComponentName,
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

  @override
  Widget build(BuildContext context) {
    return WidgetHelper.buildWidget(
      context: context,
      componentConfig: widget.componentConfig,
      padding: widget.padding,
      margin: widget.margin,
      alignment: widget.alignment,
      width: widget.width,
      height: widget.height,
      child: buildWidget(context) ?? const SizedBox.shrink(),
      componentName: widget.getComponentName,
    );
  }

  Widget? buildWidget(BuildContext context);
}

class ExampleStatefulWidget extends MiStatefulWidget {
  final Param<String, String> exampleParam = const Param('exampleParam');

  const ExampleStatefulWidget({
    super.key,
    required super.componentConfig,
  });

  const ExampleStatefulWidget.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'exampleStatefulWidget';
  @override
  String get getComponentName => componentName;

  @override
  State<ExampleStatefulWidget> createState() => _ExampleStatefulWidgetState();
}

class _ExampleStatefulWidgetState extends MiWidgetState<ExampleStatefulWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedExampleParam = resolveParam(widget.exampleParam);
    return Text(
      resolvedExampleParam ?? '',
      style: TextStyle(
        color: resolveColor('onSurface'),
      ),
    );
  }
}
