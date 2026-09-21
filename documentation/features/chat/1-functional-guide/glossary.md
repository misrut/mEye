# Glossary

### Active / Inactive message
A message is **active** if it's above the `inactiveIndex` threshold. Inactive messages are displayed but do not respond to taps. Used to lock older messages after a flow progresses.

### Chatting (buildOnChatActions)
Page config flag. If `true`, the Chat cubit subscribes to notifications and renders messages as they stream in from the backend.

### Client-sent message
A message with `sentByClient: true`. Right-aligned, no delay, user's own input (text, suggestion taps, etc.).

### Component
The `component` field in a message object. Maps to a message type (e.g., `"product"`, `"order"`, `"message"`).

### Cubit
A bloc-like state management class. **ChatCubit** extends **MiCubit** and handles message dispatch, scroll/focus, state synchronization, and action execution.

### Data key (template key)
A string like `"${_MESSAGES}"`, `"${_MESSAGES[0].text}"`, or `"${message}"`. Template keys are resolved against `state.data` at runtime. Used in message configs and action payloads to reference dynamic values.

### Default error action
A fallback action (usually showing an error message) that the cubit dispatches if an API call or custom action fails and no specific error handler is defined.

### Delay
Milliseconds to wait before displaying a bot message. Default 400ms for non-client messages. Allows time for API calls and creates a human-like typing delay.

### Inactive index
An integer threshold (`${_INACTIVE_INDEX}`). Messages with index <= inactiveIndex do not respond to user taps. Updated via `updateInactiveIndex` action.

### Message
A unit of chat displayed as a widget. Has a component type, optional text/images, optional data, and metadata (index, delay, etc.).

### Message type
A specific component: `message`, `product`, `order`, `address`, etc. Each type has a widget (e.g., ProductMessage) and a builder (ProductMessageBuilder).

### Next action
A value in `${_TEXT_FIELD_PROPS}.nextAction`. When the user hits send, this action is dispatched (often an API call). If null, the send button is disabled.

### Notification
A real-time update from the backend. Contains a messageId, data (message config), and metaData (actions to dispatch).

### Resolution / resolve
The process of replacing template keys with actual values from `state.data`. `${message}` resolves to the user's last input; `${_MESSAGES[0].text}` resolves to the first message's text, etc.

### Seen offset
The scroll position of the last message the user saw. Used by `smartScrollToBottom()` to decide whether to auto-scroll (user was already near bottom) or keep the user's current view.

### Suggestion
A pill/button below the text field. Tapping one adds a client message with the suggestion's text and triggers its action.

### Widget args
A map controlling data scoping. Passed to builders and message components to define which part of state they can see.

### Z-template, data template
A string like `"${message}"` or `"${_MESSAGES[0]}"`. Used in JSON configs to reference state values. Resolved at action execution time.
