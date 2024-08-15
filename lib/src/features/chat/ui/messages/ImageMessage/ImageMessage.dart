import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageList.dart';

import 'ImageCard.dart';

class ImageMessage extends BaseMessageList {
  final Param? imageUrl;

  @override
  const ImageMessage({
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
    required super.data,
    required super.initialCount,
    required super.incrementCount,
    required this.imageUrl,
  });

  @override
  int get defaultInitialCount => 4;

  @override
  int get defaultIncrementCount => 4;

  @override
  double get spacing => 10;

  @override
  double get runSpacing => 10;

  @override
  Widget? buildCards({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
  }) {
    return ImageCard(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: padding,
      margin: margin,
      alignment: alignment,
      color: color,
      width: width,
      height: height,
      data: data,
      constraints: constraints,
      active: active,
      imageUrl: imageUrl,
      action: null,
    );
  }
}
