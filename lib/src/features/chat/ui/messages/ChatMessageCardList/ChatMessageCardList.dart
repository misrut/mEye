import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/Message.dart';

class ChatMessageCardList extends Message {
  final ParamDeprecated<dynamic, String>? data;
  final ParamDeprecated<Map, Map>? card;

  @override
  const ChatMessageCardList({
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
    super.textStyle,
    required super.profilePhoto,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required this.data,
    this.card,
  });

  double get spacing => 8;
  double get runSpacing => 8;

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
    required bool active,
  }) {
    dynamic resolvedData = getData();
    if (resolvedData is List) {
      List list = resolvedData;
      if (list.isNotEmpty) {
        return ResponsiveBuilder(
          builder: (context, constraints, layoutType) {
            return Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (int index = 0; index < list.length; index++)
                  SizedBox(
                    width: layoutType == LayoutType.compact
                        ? constraints.maxWidth
                        : (constraints.maxWidth * 0.5 - spacing / 2),
                    child: Builder(
                      builder: (context) {
                        Map newWidgetArgs = {};
                        if (resolveParam(data) == list) {
                          newWidgetArgs = DataUtil.updateWidgetArgs(
                              widgetArgs, ['\${[$index]}']);
                        } else {
                          newWidgetArgs = Map.from(widgetArgs ?? {});
                        }
                        return buildCard(
                              data: list[index],
                              widgetArgs: newWidgetArgs,
                              active: active,
                            ) ??
                            const SizedBox.shrink();
                      },
                    ),
                  ),
              ],
            );
          },
        );
      }
    }
    return buildCard(
          data: resolvedData,
          widgetArgs: widgetArgs ?? {},
          active: active,
        ) ??
        const SizedBox.shrink();
  }

  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
  }) {
    Map? resolvedCard = resolveParam(card);
    if (resolvedCard != null) {
      resolvedCard['active'] = active;
      resolvedCard['data'] = data;
      return buildComponent(resolvedCard, widgetArgs);
    }
    return null;
  }
}
