# Architecture

The Chat feature consists of four layers: **Cubit**, **Actions**, **Message Types**, and **Helpers**.

---

## ChatCubit

**File**: `lib/src/features/chat/cubit/ChatCubit.dart`

Extends **MiCubit<ChatState>**. Manages:

- **Lifecycle**: init(), close(), error handling.
- **Action dispatch**: getAdditionalActionProcessors() registers chat-specific actions.
- **Builder registry**: getAdditionalBuilders() registers message type builders.
- **Text field and focus**: TextEditingController, FocusNode, handles input/validation.
- **Scroll control**: ScrollController, smartScrollToBottom(), slowScrollToBottom(), scrollToPosition().
- **Message management**: addLoadingMessage(), removeLastLoadingMessage(), getMessageData(), updateMessageData().
- **Notifications**: if buildOnChatActions is true, subscribes to notification stream and renders streaming messages.

### Key methods

- **init()**: called on page load; emits initial state, subscribes to notifications (if enabled).
- **onExecuteStart(action)**: lifecycle hook before action execution. Adds loading messages for addMessage/apiCall actions; clears suggestions/text field for specific action types.
- **onExecuteEnd(action)**: lifecycle hook after action execution. Replaces loading placeholders with actual widgets; handles errors; updates scroll/inactive index.
- **handleTextInput(imageStorageKey)**: user hit send. Validates input, sends message with images, triggers nextAction, clears storage.
- **selectSuggestion(suggestion)**: user tapped a suggestion pill. Wraps suggestion in selectSuggestion action and dispatches.
- **smartScrollToBottom()**: scrolls only if user is near bottom (within threshold of seen offset); otherwise maintains user's view.
- **slowScrollToBottom()**: smooth animation to bottom; duration scales with distance.
- **handleError(exception)**: removes loading message, emits defaultErrorAction or specific error handler.

### ChatState

**File**: `lib/src/features/chat/cubit/ChatState.dart`

```dart
class ChatState extends MiState {
  final List<Widget> messages;  // Rendered message widgets
  final Map data;               // State data (templates, API responses, etc.)
  final Map uiConfig;           // Chat-specific config (buildOnChatActions, defaultErrorAction)
  final PageState pageState;    // Loading/success/error
  final int updates;            // Update counter (forces UI rebuild)
}
```

copyWith() creates a new ChatState with updated fields. Used throughout the cubit to emit new states.

---

## Actions

All actions extend **MiAction** and implement execute(cubit, widgetArgs, action, data).

### AddMessageAction
**File**: `lib/src/features/chat/actions/AddMessage.dart`

Adds a message to the chat.
- Resolves the message config (template keys → actual values).
- Calls cubit.miFactory.build() to create the message widget.
- Appends to `${_MESSAGES}` in data.
- Sets action['messageUI'] for onExecuteEnd to render.

Key logic:
- If message has apiCall, resolves it first.
- If apiCall fails, stores errorAction/errorData for error handling.
- If message has data field, sets widget args to scope that data.
- Messages get index (position in chat) auto-assigned.

### SetTextFieldAction
**File**: `lib/src/features/chat/actions/SetTextField.dart`

Configures the text field (`${_TEXT_FIELD_PROPS}`):
- label, value (data key), validationRegex, validationMessage, nextAction.

### SetSuggestionsAction
**File**: `lib/src/features/chat/actions/SetSuggestions.dart`

Updates `${_SUGGESTIONS}` with pills to display below text field.

### SelectSuggestionAction
**File**: `lib/src/features/chat/actions/SelectSuggestion.dart`

User tapped a suggestion. Adds a client message and triggers the suggestion's action.

### ClearSuggestionsAction, ClearTextFieldAction
Clear suggestions or reset the text field to default state.

### InFlowAction
**File**: `lib/src/features/chat/actions/InFlow.dart`

Marks a flow step complete. Dispatches nextAction (may be routing, custom logic, etc.).

### UpdateInactiveIndexAction
**File**: `lib/src/features/chat/actions/UpdateInactiveIndex.dart`

Sets `${_INACTIVE_INDEX}`. Messages with index <= inactiveIndex no longer respond to taps.

### ScrollToMessageAction
**File**: `lib/src/features/chat/actions/ScrollToMessage.dart`

Calls cubit.scrollToPosition() (top/middle/bottom) or scrolls to a specific message index.

---

## Message Types and Builders

Each message type has three files:

1. **[Type].dart**: The widget (e.g., ProductMessage). The code below uses ProductMessage as an illustration only; domain types such as ProductMessage now ship in the misrut_commerce package (see misrut-commerce/docs/chat_messages/).
2. **[Type]Builder.dart**: The builder that instantiates the widget.
3. **[Type]Card.dart** (optional): A card variant for reuse.

### Message Type Pattern

All message widgets extend **MiStatelessWidgetDeprecated** and follow this pattern:

```dart
class ProductMessage extends ChatMessageCardList {
  final ParamDeprecated? action;
  final ParamDeprecated<bool, bool>? showCartButton;
  
  const ProductMessage({
    required super.cubit,
    required super.index,
    // ... standard params
    required this.action,
    required this.showCartButton,
  });

  @override
  Widget? buildCard({required dynamic data, required Map widgetArgs, required bool active}) {
    return ProductMessageCard(
      cubit: cubit,
      data: data,
      action: action,
      showCartButton: showCartButton,
      // ...
    );
  }
}
```

- Subclass from Message or ChatMessageCardList (depending on structure).
- Use **ParamDeprecated** to mark optional/typed fields.
- Override buildCard() (or buildMessage() for plain text) to return the UI.
- Access the active flag: inactive messages don't respond to taps.

### Builder Pattern

```dart
class ProductMessageBuilder extends IMiWidgetBuilder {
  static const String componentName = "product";
  
  @override
  Widget? build(Map config, MiCubit cubit, Map? widgetArgs) {
    return ProductMessage(
      cubit: cubit,
      widgetArgs: widgetArgs,
      action: ParamDeprecated(config['action']),
      showCartButton: ParamDeprecated(config['showCartButton'] ?? true),
      // ... resolve other fields from config
    );
  }
}
```

Builders:
- Instantiate the message widget from a JSON config.
- Resolve template keys (${...}) via cubit.getData().
- Wrap each field in ParamDeprecated so the widget can resolve it lazily.

---

## Helpers

### ChatMessageHelper
**File**: `lib/src/features/chat/helpers/ChatMessageHelper.dart`

Utilities for message rendering (styling, spacing, etc.).

### ChatMessageCardHelper
**File**: `lib/src/features/chat/helpers/ChatMessageCardHelper.dart`

Utilities for card UI styling and layout (borders, shadows, spacing).

---

## UI Shell

### ChatPage
**File**: `lib/src/features/chat/ui/ChatPage.dart`

The root chat page. Delegates to ChatPageLayout.

### ChatPageLayout
**File**: `lib/src/features/chat/ui/ChatPageLayout/ChatPageLayout.dart`

Main layout: ChatHeader (top), message list (center), ChatBottomBar (text field + suggestions).

- Manages image upload via cameraConfig.
- Handles text field submit (calls cubit.handleTextInput()).
- Observes state updates and rebuilds messages list.

### ChatHeader
**File**: `lib/src/features/chat/ui/ChatHeader/ChatHeader.dart`

Optional header (title, back button, etc.). Customizable via headerConfig.

### ChatBottomBar
**File**: `lib/src/features/chat/ui/ChatBottomBar/ChatBottomBar.dart`

Text input field + suggestions pills. Tied to cubit.chatController and cubit.focusNode.
