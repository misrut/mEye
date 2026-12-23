import 'package:flutter/material.dart';

import 'package:meye/meye_extend.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/CustomCardMessage/CustomCardChatBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/ImageUploadMessage/ImageUploadMessageBuilder.dart';
import 'package:meye/src/features/chat/ui/messages/LargeCardChat/LargeCardChatBuilder.dart';

class ChatMessageCardBuilder implements IMiWidgetBuilder {
  static const componentName = 'chatMessageCard';
  static const String typeKey = 'cardType';

  const ChatMessageCardBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    final mapped = MiExtensionRegistry.current.cardTypes[component[typeKey]];
    if (mapped != null) {
      component['component'] = mapped;
      return factory.resolve(component, cubit, widgetArgs);
    }
    switch (component[typeKey]) {
      case LargeCardChatBuilder.componentTypeName:
        component['component'] = LargeCardChatBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case CustomCardChatBuilder.componentTypeName:
        component['component'] = CustomCardChatBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case ImageUploadMessageBuilder.componentTypeName:
        component['component'] = ImageUploadMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
    }
    return const SizedBox.shrink();
  }
}
