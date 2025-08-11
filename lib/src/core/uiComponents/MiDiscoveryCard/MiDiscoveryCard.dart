import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

class MiDiscoveryCard extends MiStatelessWidget {
  final Param<Widget, Map> imageChild =
      const Param('imageChild', requiresBuild: true);
  final Param<double, num> borderRadius =
      const Param('borderRadius', helper: DoubleHelper.get);
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<dynamic, dynamic> line1 = const Param('line1');
  final Param<dynamic, dynamic> line2 = const Param('line2');
  final Param<dynamic, dynamic> line3 = const Param('line3');
  final Param<dynamic, dynamic> line4 = const Param('line4');

  const MiDiscoveryCard({
    super.key,
    required super.componentConfig,
    dynamic line1,
    dynamic line2,
    dynamic line3,
    dynamic line4,
  });

  static const String componentName = 'discoveryCard';

  @override
  String get getComponentName => componentName;

  const MiDiscoveryCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiDiscoveryCard.internal({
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
            },
          ),
        );

  @override
  Widget build(BuildContext context) {
    var resolvedAction = resolveParam(action);

    return StreamBuilder(
        stream: null,
        builder: (context, snapshot) {
          Widget? resolvedLine1 = processLine(
              line: resolveParam(line1), lineDefault: _line1TextDefault);
          Widget? resolvedLine2 = processLine(
              line: resolveParam(line2), lineDefault: _line2TextDefault);
          Widget? resolvedLine3 = processLine(
              line: resolveParam(line3), lineDefault: _line3TextDefault);
          Widget? resolvedLine4 = processLine(
              line: resolveParam(line4), lineDefault: _line4TextDefault);
          return GestureDetector(
            onTap: resolvedAction == null
                ? null
                : () {
                    cubit?.invokeAction(
                      action: resolvedAction,
                      widgetArgs: widgetArgs,
                    );
                  },
            child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    child: FittedBox(
                        fit: BoxFit.fill,
                        child: resolveParam(imageChild) ??
                            const SizedBox.shrink()),
                  ),
                ]),
          );
        });
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return null;
  }

  Widget? processLine({
    required dynamic line,
    required Map lineDefault,
  }) {
    if (line != null) {
      List newLine = [];
      if (line is List) {
        newLine = line.map((item) {
          return IMiWidgetBuilder.applyDefault(
                item: item,
                componentName: MiText.componentName,
                defaults: lineDefault,
              ) ??
              item;
        }).toList();
      } else {
        newLine = [
          IMiWidgetBuilder.applyDefault(
                item: line,
                componentName: MiText.componentName,
                defaults: lineDefault,
              ) ??
              line
        ];
      }
      // newLine = newLine
      //     .map((e) => buildComponent(e, widgetArgs))
      //     .whereType<Widget>()
      //     .toList();
      // newLine = newLine.map((e) => Flexible(child: e)).toList();
      return MiRow.builder(
        componentConfig.copyWith(
          config: {
            'children': newLine,
            'flexibleChildren': true,
            'spacing': 12,
            'runSpacing': 2,
          },
        ),
      );
    }
    return null;
  }

  final Map _line1TextDefault = const {
    'size': 16,
    'weight': 600,
    'color': 't1',
    'maxLines': 2,
  };

  final Map _line2TextDefault = const {
    'size': 15,
    'weight': 400,
    'color': 't4',
    'maxLines': 2,
  };

  final Map _line3TextDefault = const {
    'size': 14,
    'weight': 300,
    'color': 't4',
    'maxLines': 1,
  };

  final Map _line4TextDefault = const {
    'size': 15,
    'weight': 500,
    'color': 't1',
  };
}
