import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';

import 'CollapsibleGroupCard.dart';

class CollapsibleGroupMessage extends ChatMessageCardList {
  final ParamDeprecated<Map, Map>? groupCard;
  final ParamDeprecated<Map, Map>? childCard;
  final ParamDeprecated<dynamic, String>? innerChildListKey;
  final ParamDeprecated<bool, bool>? startAsCollapsed;

  @override
  const CollapsibleGroupMessage({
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
    required super.profilePhoto,
    required super.actions,
    required super.sentByClient,
    required super.delay,
    required super.data,
    required this.groupCard,
    required this.childCard,
    required this.innerChildListKey,
    required this.startAsCollapsed,
  });

  @override
  double get runSpacing => 8;

  @override
  double get spacing => 8;

  @override
  Widget? buildCards({
    required BuildContext context,
    required bool active,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        dynamic resolvedData = getData();
        if (resolvedData is List) {
          List list = resolvedData;
          if (list.isNotEmpty) {
            return Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (int index = 0; index < list.length; index++)
                  Builder(
                    builder: (context) {
                      Map newWidgetArgs = {};
                      if (resolveParam(data) == list) {
                        newWidgetArgs = DataUtil.updateWidgetArgs(
                            widgetArgs, ['\${[$index]}']);
                      } else {
                        newWidgetArgs = Map.from(widgetArgs ?? {});
                      }
                      return buildConstrainedCard(
                            data: list[index],
                            widgetArgs: newWidgetArgs,
                            active: active,
                            constraints: constraints,
                            index: index,
                          ) ??
                          const SizedBox.shrink();
                    },
                  ),
              ],
            );
          }
        }
        if (resolvedData != null) {
          return buildConstrainedCard(
                data: resolvedData,
                widgetArgs: widgetArgs ?? {},
                active: active,
                constraints: constraints,
                index: 0,
              ) ??
              const SizedBox.shrink();
        }
        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
  }) {
    return null;
  }

  Widget? buildConstrainedCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
    required BoxConstraints constraints,
    required int index,
  }) {
    return CollapsibleGroupCardBody.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: {
        "padding": padding,
        "margin": margin,
        "alignment": alignment,
        "color": color,
        "width": width,
        "height": height,
        "data": data,
        "active": active,
        "groupCard": groupCard?.value,
        "childCard": childCard?.value,
        "innerChildListKey": innerChildListKey?.value,
        "constraints": constraints,
        "index": index,
        "startAsCollapsed": startAsCollapsed?.value,
      },
    ));
  }
}
