import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardList.dart';

import 'ProductMessageCard.dart';

class ProductMessage extends ChatMessageCardList {
  final ParamDeprecated? action;
  final ParamDeprecated<bool, bool>? showMerchDetails;
  final ParamDeprecated<bool, bool>? showCartButton;

  @override
  const ProductMessage({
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
    required this.action,
    required this.showMerchDetails,
    required this.showCartButton,
  });

  @override
  Widget? buildCard({
    required dynamic data,
    required Map widgetArgs,
    required bool active,
  }) {
    return ProductMessageCard(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: padding,
      margin: margin,
      alignment: alignment,
      color: color,
      width: width,
      height: height,
      data: data,
      active: active,
      action: action,
      showMerchDetails: showMerchDetails,
      showCartButton: showCartButton,
    );
  }
}
