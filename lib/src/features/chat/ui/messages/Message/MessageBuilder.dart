import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ActionMessage/ActionMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/AddressMessage/AddressMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardListBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/SmallCardMessage/SmallCardMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CategoryMessage/CategoryMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CollapsibleGroupMessage/CollapsibleGroupMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ImageMessage/ImageMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/MerchantMessage/MerchantMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderMessage/OrderMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderSummaryMessage/OrderSummaryMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageBuilder.dart';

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
      case ProductMessageBuilder.componentTypeName:
        component['component'] = ProductMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case CategoryMessageBuilder.componentTypeName:
        component['component'] = CategoryMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case OrderSummaryMessageBuilder.componentTypeName:
        component['component'] = OrderSummaryMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case OrderMessageBuilder.componentTypeName:
        component['component'] = OrderMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case MerchantMessageBuilder.componentTypeName:
        component['component'] = MerchantMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case ImageMessageBuilder.componentTypeName:
        component['component'] = ImageMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case AddressMessageBuilder.componentTypeName:
        component['component'] = AddressMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
      case CollapsibleGroupMessageBuilder.componentTypeName:
        component['component'] = CollapsibleGroupMessageBuilder.componentName;
        return factory.resolve(component, cubit, widgetArgs);
    }
    return Message(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      index: component['index'],
      text: Param.nullable<String, String>(component['text']),
      profilePhoto: Param.nullable<String, String>(component['profilePhoto']),
      actions: Param.nullable<List, List>(component['actions']),
      sentByClient: Param.nullable<bool, bool>(component['sentByClient']),
      delay: Param.nullable<int, int>(component['delay']),
      textStyle: Param.nullable<String, String>(component['textStyle']),
      maxLines: Param.nullable<int, int>(component['maxLines']),
      images: Param.nullable<List, List>(component['images']),
    );
  }
}
