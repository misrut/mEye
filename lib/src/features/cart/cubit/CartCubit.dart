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
import 'package:misrut_core/src/features/cart/ui/CartAddButton/CartAddButtonBuilder.dart';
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
    return {
      CartAddButtonBuilder.componentName: const CartAddButtonBuilder(),
    };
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
              "text": "View Menu",
              "action": {
                "actionType": "inFlow",
                "nextAction": "viewMenu",
                "inputMessage": "View Menu"
              }
            },
            {
              "text": "View Cart",
              "action": {
                "actionType": "inFlow",
                "nextAction": "viewCart",
                "inputMessage": "View Cart"
              }
            }
          ]
        }
      ];

  @override
  void initChat() {
    Map? cartConfig = json.decode(json.encode((state.uiConfig['cart'])));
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
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    return data;
  }
}
