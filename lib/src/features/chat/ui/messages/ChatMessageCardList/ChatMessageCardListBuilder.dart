import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCardBuilder.dart';

import 'ChatMessageCardList.dart';

class ChatMessageCardListBuilder implements IMiWidgetBuilder {
  static const componentName = 'messageCardList';
  static const componentTypeName = 'cardList';
  static const componentTypeNameSecondary = 'card';

  const ChatMessageCardListBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    Map? card;
    if (component['cardType'] != null) {
      card = {...component};
      card["component"] = ChatMessageCardBuilder.componentName;
    }
    return ChatMessageCardList(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      index: component['index'],
      text: ParamDeprecated.nullable<String, String>(component['text']),
      profilePhoto: ParamDeprecated.nullable<String, String>(component['profilePhoto']),
      actions: ParamDeprecated.nullable<List, List>(component['actions']),
      sentByClient: ParamDeprecated.nullable<bool, bool>(component['sentByClient']),
      delay: ParamDeprecated.nullable<int, int>(component['delay']),
      data: ParamDeprecated.nullable<dynamic, String>(component['data']),
      card: ParamDeprecated.nullable<Map, Map>(card),
      textStyle: ParamDeprecated.nullable<String, String>(component['textStyle'])
    );
  }
}
