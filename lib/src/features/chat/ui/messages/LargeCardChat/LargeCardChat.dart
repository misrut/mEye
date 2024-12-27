import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class LargeCardChat extends ChatMessageCard {
  final ParamDeprecated<List, List>? children;

  const LargeCardChat({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.data,
    required super.active,
    required this.children,
    required super.action,
  });

  @override
  Widget? buildCardBody(BuildContext context) {
    if (resolveParam(children) == null) {
      return null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: getChildren(resolveParam(children)),
    );
  }

  List<Widget> getChildren(List? children) {
    if (children == null) {
      return [];
    }
    List<Widget?> finalSections = [];
    for (var child in children) {
      Map? resolvedChild = resolve(child);
      if (resolvedChild != null) {
        finalSections.add(buildComponent(resolvedChild, widgetArgs));
      }
    }
    return finalSections.whereType<Widget>().toList();
  }
}
