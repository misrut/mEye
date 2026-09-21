# Workflows

How a Chat page is wired up and how user interactions flow through the system.

---

## Page configuration

A host app defines a `chat.json` page:

```json
{
  "component": "chatPage",
  "data": {},
  "uiConfig": {
    "buildOnChatActions": false,
    "defaultErrorAction": [...]
  }
}
```

The page is loaded by the router; if it matches a Chat route, the framework:
1. Creates a **ChatCubit** (or subclass, if the host app provides one).
2. Calls **cubit.init()**, which invokes the `"init"` action from the page config.
3. The init action typically fetches initial messages and sets up suggestions.

---

## User sends a message

User types "Hello" and taps send:

1. **handleTextInput()** is called (called from ChatPageLayout's text field submit).
2. Validates input (optional regex).
3. Adds a **client-sent message** to the chat (right-aligned, no delay).
4. Updates `${message}` with the user's text.
5. Dispatches the **nextAction** (configured in `${_TEXT_FIELD_PROPS}.nextAction`).
   - This is often an API call that generates a response.
6. Clears the text field, suggestions, and `${CHAT_UPLOADED_IMAGES}`.

---

## Backend responds

The `nextAction` might be an API call:

```json
{
  "actionType": "apiCall",
  "endpoint": "/chat/reply",
  "method": "POST",
  "body": { "message": "${message}" },
  "showLoadingMessage": true,
  "resolvedData": "${resolvedData}"
}
```

After the API call succeeds:

1. The cubit's **onExecuteEnd()** hook is called.
2. For `apiCall` actions with a response, the response is merged into state.data.
3. If **resolvedData** points to a value, that value can be used to template the next message.

The backend response often includes nested **chatActions** in the metadata:

```json
{
  "data": { "message": "Thanks for ordering!" },
  "metaData": {
    "chatActions": [
      { "actionType": "addMessage", "message": {...} },
      { "actionType": "setSuggestions", "suggestions": [...] }
    ]
  }
}
```

---

## User taps a suggestion

Suggestions are pills configured via **setSuggestions** action. Tapping one:

1. Calls **selectSuggestion()** in the cubit.
2. Adds a **client-sent message** with the suggestion's text.
3. Dispatches the suggestion's **action** (often an API call or flow step).

---

## Host app dispatches custom actions

Host apps subclass **ChatCubit** and override:
- **getAdditionalChatActionProcessors()**: register custom action types (e.g., `"goToCheckout"`, `"saveCart"`).
- **getAdditionalChatBuilders()**: register custom message type builders.
- **invokeCustomAction()**: handle host-specific logic (routing, native calls, etc.).

Example:

```dart
class MerchantChatCubit extends ChatCubit {
  @override
  Map<String, MiAction>? getAdditionalChatActionProcessors() {
    return {
      "goToCheckout": const GoToCheckoutAction(),
      "capturePayment": const CapturePaymentAction(),
    };
  }
}
```

---

## Message with images

Users can attach images to messages (via ImageUploadMessage):

1. User picks an image from their device.
2. Image is uploaded to S3 (via ImageUploadAction, which calls the host app's upload endpoint).
3. Upon success, image is stored in `${CHAT_UPLOADED_IMAGES}` (or custom imageStorageKey).
4. When user sends the message, images are attached:
   ```json
   {
     "actionType": "addMessage",
     "message": {
       "component": "message",
       "text": "Check this out",
       "images": [{ "s3Url": "https://...", "s3Path": "..." }],
       "sentByClient": true
     }
   }
   ```
5. Images are cleared from storage after the message is sent.

---

## Loading states and scrolling

When a message is added:

1. A **loading placeholder** (animated spinner) is inserted.
2. The cubit calls **smartScrollToBottom()** (scroll if user is near bottom).
3. After the delay (default 400ms), the placeholder is replaced with the actual widget.
4. Scroll is updated again to keep the new message visible.

For slow scroll to bottom (distance > 300px):
- Duration scales with distance: `(distance / 4) milliseconds`.
- Allows user to watch the chat scroll smoothly without jumping.

---

## Error handling

If an action fails (e.g., API call returns error):

1. The cubit's **handleError()** is invoked.
2. If the action has an **errorHandling** map with the error code, that action is dispatched.
3. Otherwise, the **defaultErrorAction** is used (usually shows "Whoops! Something went wrong!" + a "Refresh" button).

---

## Notification streaming

If `buildOnChatActions: true`:

1. The cubit subscribes to `notificationRepository.stream`.
2. Each notification has `messageId`, `data`, and `metaData.chatActions`.
3. The notification data is stored in state (keyed by messageId).
4. The chatActions are dispatched (usually adding/updating messages in the UI).

This powers real-time chat updates without polling.

---

## Flow completion and routing

Chat flows often end with a signal to the host app. Common patterns:

- **inFlow action**: `{ "actionType": "inFlow", "nextAction": "orderPlaced" }` — signals that a step is complete, may trigger routing or other host logic.
- **Custom action**: `{ "actionType": "goToHome" }` — host's custom action that navigates away from the chat.

The host app's ChatCubit subclass intercepts these in **invokeCustomAction()** and handles routing/state updates.
