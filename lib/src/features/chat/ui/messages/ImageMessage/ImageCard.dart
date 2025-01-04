import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class ImageCard extends ChatMessageCard {
  final Param? imageUrl;

  const ImageCard({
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
    required super.action,
    required this.imageUrl,
  });

  @override
  Widget? buildWidget(BuildContext context) {
    List imageUrls = [];
    var resolvedImageUrl = resolveParam(imageUrl);
    if (resolvedImageUrl is List) {
      imageUrls = resolvedImageUrl;
    } else if (resolvedImageUrl is String) {
      imageUrls.add(resolvedImageUrl);
    }
    if (imageUrls.isEmpty) {
      return null;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: resolveColor('t3'),
          ),
          clipBehavior: Clip.antiAliasWithSaveLayer,
          height: constraints.maxWidth,
          width: constraints.maxWidth,
          child: MiNetworkImage.internal(
            cubit: cubit,
            widgetArgs: widgetArgs,
            imageUrl: imageUrls[0],
          ),
        );
      }
    );
  }
}
