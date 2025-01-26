import 'package:flutter/material.dart';
import 'package:graphic/graphic.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiLineChart extends MiStatelessWidget {
  final Param<String, String> xVariableKey = const Param('xVariableKey');
  final Param<String, String> yVariableKey = const Param('yVariableKey');
  final Param<double, num> lineWidth =
      const Param('lineWidth', defaultValue: 1, helper: DoubleHelper.get);
  final Param<Color, String> lineColor =
      const Param('lineColor', defaultValue: 'tertiary');
  final Param<List, List> lineData = const Param('lineData');
  final Param<List, List> header = const Param('header', requiresBuild: true);

  static const String componentName = 'lineChart';
  @override
  String get getComponentName => componentName;

  const MiLineChart({
    super.key,
    required super.componentConfig,
  });

  const MiLineChart.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  String accessor(dynamic map) {
    String resolvedXVariableKey = resolveParamToString(xVariableKey) ?? '';
    return map[resolvedXVariableKey].toString();
  }

  num yAccessor(dynamic map) {
    String resolvedYVariableKey = resolveParamToString(yVariableKey) ?? '';
    return (map[resolvedYVariableKey] ?? double.nan) as num;
  }

  @override
  Widget buildWidget(BuildContext context) {
    String resolvedXVariableKey = resolveParamToString(xVariableKey) ?? '';
    String resolvedYVariableKey = resolveParamToString(yVariableKey) ?? '';
    List resolvedLineData = resolveParam(lineData) ?? [];
    // print(typeOd)
    return Container(
      padding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...(resolveParam(header) ?? []).cast<Widget>(),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Chart(
              data: resolvedLineData,
              variables: {
                resolvedXVariableKey: Variable(
                  accessor: accessor,
                  scale: OrdinalScale(
                    inflate: false,
                    tickCount: 5,
                  ),
                ),
                resolvedYVariableKey: Variable(
                  accessor: yAccessor,
                  scale: LinearScale(
                    tickCount: 5,
                  ),
                ),
              },
              marks: [
                AreaMark(
                  shape: ShapeEncode(value: BasicAreaShape(smooth: true)),
                  color: ColorEncode(
                    value: resolveParam(lineColor)?.withOpacity(0.2),
                  ),
                ),
                LineMark(
                  shape: ShapeEncode(
                      value: BasicLineShape(
                    smooth: true,
                  )),
                  size: SizeEncode(value: resolveParam(lineWidth)),
                  color: ColorEncode(
                    value: resolveParam(lineColor),
                  ),
                ),
              ],
              axes: [
                Defaults.horizontalAxis,
                Defaults.verticalAxis..grid = null,
              ],
              selections: {
                'touchMove': PointSelection(
                  on: {
                    GestureType.scaleUpdate,
                    GestureType.tapDown,
                    GestureType.longPressMoveUpdate
                  },
                  dim: Dim.x,
                )
              },
              tooltip: TooltipGuide(
                followPointer: [false, true],
                align: Alignment.topLeft,
                offset: const Offset(-20, -20),
                radius: const Radius.circular(4),
              ),
              crosshair: CrosshairGuide(
                followPointer: [false, false],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
