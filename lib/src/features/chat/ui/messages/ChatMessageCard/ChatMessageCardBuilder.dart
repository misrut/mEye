import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CustomCardMessage/CustomCardChatBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ImageUploadMessage/ImageUploadMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/LargeCardChat/LargeCardChatBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageCardBuilder.dart';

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
    switch (component[typeKey]) {
      case ProductMessageCardBuilder.componentTypeName:
        component['component'] = ProductMessageCardBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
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
