import 'dart:async';
import 'dart:convert';

import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/features/cart/actions/CartAction.dart';
import 'package:misrut_core/src/features/cart/actions/CreateCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/DecrementCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/EditCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/IncrementCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/ReviewCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/SaveCartAction.dart';
import 'package:misrut_core/src/features/cart/actions/SetCartItemsAction.dart';
import 'package:misrut_core/src/features/cart/actions/SetProductCartMapAction.dart';
import 'package:misrut_core/src/features/cart/actions/UpdateCartAction.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class CartCubit extends ChatCubit<ChatState> {
  CartCubit({
    required super.context,
  }) : super(initialState: ChatState.init());

  @override
  Map<String, MiAction>? getAdditionalChatActionProcessors() {
    return {
      CartAction.actionType: const CartAction(),
      CreateCartAction.actionType: const CreateCartAction(),
      UpdateCartAction.actionType: const UpdateCartAction(),
      SetCartItemsAction.actionType: const SetCartItemsAction(),
      SetProductCartMapAction.actionType: const SetProductCartMapAction(),
      IncrementCartAction.actionType: const IncrementCartAction(),
      DecrementCartAction.actionType: const DecrementCartAction(),
      ReviewCartAction.actionType: const ReviewCartAction(),
      EditCartAction.actionType: const EditCartAction(),
      SaveCartAction.actionType: const SaveCartAction(),
    };
  }

  @override
  Map<String, IMiWidgetBuilder>? getAdditionalChatBuilders() {
    return {};
  }

  @override
  dynamic get defaultErrorAction => [
        {
          "actionType": "addMessage",
          "message": {
            "component": "message",
            "text": "Whoops! Something went wrong!",
          }
        },
        {
          "actionType": "setSuggestions",
          "suggestions": [
            {
              "text": "Main menu",
              "action": {
                "actionType": "inFlow",
                "nextAction": "mainMenu",
                "inputMessage": "Main menu"
              }
            },
            {
              "text": "Review order",
              "action": {
                "actionType": "inFlow",
                "nextAction": "reviewOrder",
                "inputMessage": "Review order"
              }
            }
          ]
        }
      ];

  @override
  void initChat() {
    Map<String, dynamic>? cartConfig =
        json.decode(json.encode((state.uiConfig['cart'])));
    if (cartConfig != null) {
      updateData(key: "\${cart}", value: cartConfig, widgetArgs: {});
      if (cartConfig['enabled'] == null) {
        updateData(key: "\${cart.enabled}", value: true, widgetArgs: {});
      }
      // else {
      //   updateData(
      //       key: "\${cart.enabled}",
      //       value: resolve("\${cart.enabled}"),
      //       widgetArgs: {});
      // }
    }
  }

  @override
  Future<Map<String, dynamic>> invokeCustomAction({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    return data;
  }
}
