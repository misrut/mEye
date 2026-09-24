# Extending

How to add custom actions and message types to the Chat feature.

---

## Adding a custom action

### 1. Define the action class

Create a new file in your host app (e.g., `lib/actions/GoToCheckoutAction.dart`):

```dart
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class GoToCheckoutAction extends MiAction {
  static const String actionType = 'goToCheckout';

  const GoToCheckoutAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Implement your logic here
    // e.g., route to checkout, update cart state, etc.
    
    // Update data if needed:
    DataUtil.updateValue(
      key: "\${cartId}",
      value: action['cartId'],
      data: data,
      extraArgs: {},
    );
    
    // Return updated data
    return data;
  }
}
```

### 2. Register the action in your ChatCubit subclass

```dart
class MerchantChatCubit extends ChatCubit {
  @override
  Map<String, MiAction>? getAdditionalChatActionProcessors() {
    return {
      GoToCheckoutAction.actionType: const GoToCheckoutAction(),
      MyCustomAction.actionType: const MyCustomAction(),
    };
  }
}
```

### 3. Use the action in your chat page JSON

```json
{
  "actionType": "goToCheckout",
  "cartId": "${cartId}"
}
```

---

## Adding a custom message type

### 1. Define the message widget

Create a new file (e.g., `lib/widgets/CustomPromoMessage.dart`):

```dart
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/features/chat/ui/messages/Message/Message.dart';

class CustomPromoMessage extends Message {
  final ParamDeprecated<String, String>? promoTitle;
  final ParamDeprecated<String, String>? promoDescription;
  final ParamDeprecated? promoAction;

  const CustomPromoMessage({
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
    required this.promoTitle,
    required this.promoDescription,
    required this.promoAction,
  });

  @override
  Widget? buildCards({
    required BuildContext context,
    required bool active,
  }) {
    String? title = resolveParam(promoTitle);
    String? description = resolveParam(promoDescription);
    dynamic action = resolveParam(promoAction);

    if (title == null) return null;

    return GestureDetector(
      onTap: active && action != null
          ? () {
              (cubit as ChatCubit?)?.invokeAction(
                action: action,
                widgetArgs: widgetArgs,
              );
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (description != null)
              Text(
                description,
                style: TextStyle(fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }
}
```

### 2. Define the builder

```dart
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:flutter/material.dart';

class CustomPromoMessageBuilder extends IMiWidgetBuilder {
  static const String componentName = "customPromo";

  const CustomPromoMessageBuilder();

  @override
  Widget? build(Map config, MiCubit cubit, Map? widgetArgs) {
    return CustomPromoMessage(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      alignment: Alignment.center,
      color: Colors.transparent,
      width: null,
      height: null,
      index: config['index'],
      text: ParamDeprecated(config['text']),
      profilePhoto: ParamDeprecated(config['profilePhoto']),
      actions: ParamDeprecated(config['actions']),
      sentByClient: ParamDeprecated(config['sentByClient'] ?? false),
      delay: ParamDeprecated(config['delay']),
      promoTitle: ParamDeprecated(config['promoTitle']),
      promoDescription: ParamDeprecated(config['promoDescription']),
      promoAction: ParamDeprecated(config['promoAction']),
    );
  }
}
```

### 3. Register the builder in your ChatCubit subclass

```dart
class MerchantChatCubit extends ChatCubit {
  @override
  Map<String, IMiWidgetBuilder>? getAdditionalChatBuilders() {
    return {
      CustomPromoMessageBuilder.componentName: const CustomPromoMessageBuilder(),
    };
  }
}
```

### 4. Use the message type in your chat page JSON

```json
{
  "component": "customPromo",
  "text": "Special offer!",
  "promoTitle": "20% off today",
  "promoDescription": "Use code FLASH20 at checkout",
  "promoAction": {
    "actionType": "goToCheckout"
  }
}
```

---

## Subclassing ChatCubit

To add custom logic to your chat, create a subclass:

```dart
class MerchantChatCubit extends ChatCubit {
  // Override to register custom actions
  @override
  Map<String, MiAction>? getAdditionalChatActionProcessors() {
    return {
      GoToCheckoutAction.actionType: const GoToCheckoutAction(),
    };
  }

  // Override to register custom message builders
  @override
  Map<String, IMiWidgetBuilder>? getAdditionalChatBuilders() {
    return {
      CustomPromoMessageBuilder.componentName: const CustomPromoMessageBuilder(),
    };
  }

  // Override for custom initialization
  @override
  void initChat() {
    // Load initial messages, set up repositories, etc.
  }

  // Override for custom action handling
  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (action['actionType'] == 'goToHome') {
      // Custom navigation logic
    }
    return data;
  }
}
```

Then configure your page to use this cubit (via app_config or router setup).

---

## Best practices

1. **Use ParamDeprecated for all fields**: ensures lazy resolution and template support.
2. **Check the active flag**: respect inactive messages in your custom UI.
3. **Scope data with widgetArgs**: nested components should reference their own data.
4. **Use DataUtil.updateValue()**: prefer centralized state updates over direct mutation.
5. **Error handling**: catch exceptions in execute() and return data; let the cubit's handleError() handle bubbling.
6. **Document your component**: include JSON schema examples in your codebase.

---

## Common extension points

- **Image upload**: override ImageUploadAction or create a custom upload action.
- **Routing and flow control**: create a custom action that calls invokeAction() or navigates away.
- **Data validation**: add regex/custom validators to setTextField action.
- **Styling and theming**: override message widget methods (messageColor(), messageBorder(), etc.) or use custom message types.
- **Scroll behavior**: override scrollToBottom(), smartScrollToBottom(), or scrollToPosition() in your ChatCubit subclass.
- **Notification handling**: override handleNotification() to customize real-time message streaming.
