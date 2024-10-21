import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/WidgetHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';

export 'package:misrut_core/src/core/models/Param.dart';

abstract class MiStatefulWidget extends StatefulWidget {
  final MiCubit? cubit;
  final Map? widgetArgs;
  final Param<EdgeInsets, List>? padding;
  final Param<EdgeInsets, List>? margin;
  final Param<Alignment, String>? alignment;
  final Param<Color, String>? color;
  final Param<double, num>? width;
  final Param<double, num>? height;

  String get componentName => 'statefulWidget';

  const MiStatefulWidget({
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
}

abstract class MiState<W extends MiStatefulWidget> extends State<W> {
  dynamic get defaultThemeValues => WidgetHelper.defaultThemeValues(
        componentName: widget.componentName,
        cubit: widget.cubit,
      );

  Color? resolveColor(String? color) => WidgetHelper.resolveColor(
        color: color,
        cubit: widget.cubit,
      );

  dynamic resolve(
    dynamic value, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolve(
        value: value,
        cubit: widget.cubit,
        widgetArgs: widgetArgs ?? widgetArgs,
        root: root,
      );

  T? resolveParam<T, E>(
    Param<T, E>? param, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolveParam(
        param: param,
        cubit: widget.cubit,
        widgetArgs: widgetArgs ?? widgetArgs,
        root: root,
      );

  String? resolveParamToString(
    Param? param, {
    bool root = false,
    Map? widgetArgs,
  }) =>
      WidgetHelper.resolveParamToString(
        param: param,
        cubit: widget.cubit,
        widgetArgs: widgetArgs ?? widgetArgs,
        root: root,
      );

  @override
  Widget build(BuildContext context) {
    return WidgetHelper.buildWidget(
      context: context,
      cubit: widget.cubit,
      widgetArgs: widget.widgetArgs,
      padding: widget.padding,
      margin: widget.margin,
      alignment: widget.alignment,
      width: widget.width,
      height: widget.height,
      child: buildWidget(context) ?? const SizedBox.shrink(),
    );
  }

  Widget? buildWidget(BuildContext context);
}

class ExampleStatefulWidget extends MiStatefulWidget {
  final Param<String, String>? exampleParam;

  const ExampleStatefulWidget({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.exampleParam,
  });

  @override
  String get componentName => 'exampleStatefulWidget';

  @override
  State<ExampleStatefulWidget> createState() => _ExampleStatefulWidgetState();
}

class _ExampleStatefulWidgetState extends MiState<ExampleStatefulWidget> {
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
