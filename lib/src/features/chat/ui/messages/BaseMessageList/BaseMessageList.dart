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
  double get spacing => 10;
  double get runSpacing => 10;

  dynamic getData() {
    var resolvedData = resolveParam(data);
    return resolvedData;
  }

  Color? cardColor(bool active) {
    if (active) {
      return resolveColor('lightAccent2');
    } else {
      return resolveColor('disabled');
    }
  }

  @override
  Widget? buildMessageBody({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
  }) {
    dynamic resolvedData = getData();
    List list = [];
    if (resolvedData is List) {
      list = resolvedData;
    }
    int resolvedInitialCount =
        resolveParam(initialCount) ?? defaultInitialCount;
    int resolvedIncrementCount =
        resolveParam(incrementCount) ?? defaultIncrementCount;
    if (list.isNotEmpty) {
      int showCount = getMessageData('showCount') ?? resolvedInitialCount;
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (int i = 0;
              i < (list.length > showCount ? showCount : list.length);
              i++)
            Builder(builder: (context) {
              Map<String, dynamic> newWidgetArgs = {};
              if (resolveParam(data) == list) {
                newWidgetArgs =
                    DataUtil.updateWidgetArgs(widgetArgs, ['\${[$i]}']);
              } else {
                newWidgetArgs = Map.from(widgetArgs ?? {});
              }
              return buildCard(
                    data: list[i],
                    widgetArgs: newWidgetArgs,
                    constraints: constraints,
                    active: active,
                  ) ??
                  const SizedBox.shrink();
            }),
          if (list.length > showCount)
            GestureDetector(
              onTap: () {
                updateMessageData(
                    'showCount', showCount + resolvedIncrementCount);
                // setState(() {
                //   showCount += resolvedIncrementCount;
                // });
              },
              child: Container(
                width: constraints.maxWidth,
                padding: const EdgeInsets.fromLTRB(17, 14, 9, 4),
                decoration: BoxDecoration(
                  color: cardColor(active),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, bottom: 10),
                  child: Text(
                    'Show more',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: resolveColor('darkAccent'),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            )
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
