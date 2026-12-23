import 'package:flutter/material.dart';

import 'package:meye/meye_extend.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/ActionMessage/ActionMessageBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardListBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/SmallCardMessage/SmallCardMessageBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/CollapsibleGroupMessage/CollapsibleGroupMessageBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/ImageMessage/ImageMessageBuilder.dart';

import 'Message.dart';

class MessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'message';

  const MessageBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    widgetArgs['index'] = component['index'];
    final mapped = MiExtensionRegistry.current.messageTypes[component['messageType']];
    if (mapped != null) {
      component['component'] = mapped;
      return factory.resolve(component, cubit, widgetArgs);
    }
    switch (component['messageType']) {
      case ChatMessageCardListBuilder.componentTypeName ||
            ChatMessageCardListBuilder.componentTypeNameSecondary:
        component['component'] = ChatMessageCardListBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case SmallCardMessageBuilder.componentTypeName:
        component['component'] = SmallCardMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case ActionMessageBuilder.componentTypeName:
        component['component'] = ActionMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case ImageMessageBuilder.componentTypeName:
        component['component'] = ImageMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case CollapsibleGroupMessageBuilder.componentTypeName:
        component['component'] = CollapsibleGroupMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
    }
    return Message(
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
      textStyle: ParamDeprecated.nullable<String, String>(component['textStyle']),
      maxLines: ParamDeprecated.nullable<int, int>(component['maxLines']),
      images: ParamDeprecated.nullable<List, List>(component['images']),
    );
  }
}
