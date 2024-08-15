import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/Message.dart';

class BaseMessageList extends Message {
  final Param<dynamic, String>? data;
  final Param<int, int>? initialCount;
  final Param<int, int>? incrementCount;

  @override
  const BaseMessageList({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.index,
    required super.text,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required this.data,
    required this.initialCount,
    required this.incrementCount,
  });

  int get defaultInitialCount => 4;
  int get defaultIncrementCount => 4;
  double get spacing => 4;
  double get runSpacing => 4;

  dynamic getData() {
    var resolvedData = resolveParam(data);
    return resolvedData;
  }

  Color? cardColor(bool active) {
    if (active) {
      return resolveColor('lightAccent');
    } else {
      return resolveColor('disabled');
    }
  }

  int get crossAxisCount => 1;

  @override
  Widget? buildCards({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
  }) {
    dynamic resolvedData = getData();
    List list = [];
    if (resolvedData is List) {
      list = resolvedData;
    }
    if (list.isNotEmpty) {
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (int index = 0; index < list.length; index++)
            Builder(
              builder: (context) {
                Map<String, dynamic> newWidgetArgs = {};
                if (resolveParam(data) == list) {
                  newWidgetArgs =
                      DataUtil.updateWidgetArgs(widgetArgs, ['\${[$index]}']);
                } else {
                  newWidgetArgs = Map.from(widgetArgs ?? {});
                }
                return buildCard(
                      data: list[index],
                      widgetArgs: newWidgetArgs,
                      constraints: constraints,
                      active: active,
                    ) ??
                    const SizedBox.shrink();
              },
            ),
        ],
      );
    }
    if (data != null) {
      return buildCard(
            data: resolvedData,
            widgetArgs: widgetArgs ?? {},
            constraints: constraints,
            active: active,
          ) ??
          const SizedBox.shrink();
    }
    return null;
  }

  Widget? buildCard({
    required dynamic data,
    required Map<String, dynamic> widgetArgs,
    required BoxConstraints constraints,
    required bool active,
  }) {
    return null;
  }
}
