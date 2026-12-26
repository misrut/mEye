# Cubit and state mechanics

Deep-dive into ChatCubit lifecycle, state synchronization, and action execution.

---

## ChatState structure

**File**: `lib/src/features/chat/cubit/ChatState.dart`

```dart
class ChatState extends MiState {
  final List<Widget> messages;      // Rendered message widgets
  final Map data;                   // Raw state data (JSON)
  final Map uiConfig;               // Chat config (buildOnChatActions, defaultErrorAction)
  final Map pageArgs;               // Page initialization args
  final Widget? ui;                 // The rendered UI tree (from MiCubit)
  final PageState pageState;        // Loading / success / error
  final String stateMessage;        // Status message (e.g., "working")
  final int updates;                // Update counter (forces rebuild)
}
```

### Data structure

Inside `state.data`:

```
{
  "${_MESSAGES}": [                    // Message configs (not widgets)
    { "component": "message", "text": "...", "index": 0, ... },
    { "component": "product", "data": [...], "index": 1, ... }
  ],
  "${_SUGGESTIONS}": [                 // Pills below text field
    { "text": "Yes", "action": {...} },
    { "text": "No", "action": {...} }
  ],
  "${_TEXT_FIELD_PROPS}": {            // Text input configuration
    "label": "Message",
    "value": "${message}",             // Where to store input
    "validationRegex": null,
    "validationMessage": null,
    "nextAction": {...}                // What to do on send
  },
  "${message}": "user input text",     // Last message entered
  "${_INACTIVE_INDEX}": 1,             // Messages with index <= this are read-only
  "${_SEEN_OFFSET}": 500.0,            // Last scroll position (tracked by cubit)
  
  // Message-specific data
  "${_MESSAGES[0].loaded}": true,      // Has this message finished loading?
  "${_MESSAGES[0].data}": {...},       // Message's nested data object
  
  // API response data
  "${cartId}": "CART123",              // Custom keys set by actions
  "${products}": [...]
}
```

### copyWith() pattern

```dart
ChatState copyWith({
  Map? data,
  Map? uiConfig,
  List<Widget>? messages,
  ...
}) {
  return ChatState(
    data: data ?? this.data,
    uiConfig: uiConfig ?? this.uiConfig,
    messages: messages ?? this.messages,
    ...
  );
}
```

Used throughout to create new states without mutation.

---

## Cubit initialization and lifecycle

### init() — called on page load

```dart
void init() async {
  emit(state.copyWith(
    pageState: PageState.success,
    messages: [],
    data: Map.from(state.pageArgs)
  ) as T);
  
  updateData(key: "${_MESSAGES}", value: [], widgetArgs: {});
  updateData(key: inactiveIndexKey, value: -1, widgetArgs: {});
  seenOffset = 0;
  updateData(key: "${_TEXT_FIELD_PROPS}", value: {
    "label": "Message",
    "value": "${message}",
    "nextAction": null,
  }, widgetArgs: {});
  updateData(key: "${message}", value: null, widgetArgs: {});
  
  // Subscribe to notifications (if enabled)
  bool buildOnChatActions = state.data['uiConfig']['buildOnChatActions'] ?? false;
  if (buildOnChatActions && notificationRepository != null) {
    _notificationSubscription = notificationRepository!.stream.listen(handleNotification);
  }
  
  // Load custom default error action
  dynamic defaultErrorAction = state.uiConfig["defaultErrorAction"];
  if (defaultErrorAction != null) {
    this.defaultErrorAction = defaultErrorAction;
  }
  
  initChat();  // Hook for subclasses
  await invokeAction(action: 'init', widgetArgs: null);  // Dispatch init action
}
```

Key points:
- Initializes all state keys to default values.
- Merges pageArgs into state.data.
- Subscribes to notifications if buildOnChatActions is true.
- Dispatches the init action (which typically fetches initial messages).

### close() — cleanup

```dart
Future<void> close() {
  _notificationSubscription?.cancel();
  return super.close();
}
```

Cancels notification subscription to prevent memory leaks.

---

## Action execution lifecycle

### Three phases: start, execute, end

1. **onExecuteStart(action, data, widgetArgs)**
   - Pre-execution hook.
   - For addMessage: insert loading placeholder, smart scroll.
   - For clearTextField: reset text field props.
   - Emit state to reflect changes.

2. **resolveAction(action, data, widgetArgs)** ← in MiCubit
   - Call MiAction.execute() for the action type.
   - Return updated data.

3. **onExecuteEnd(action, data, widgetArgs)**
   - Post-execution hook.
   - For addMessage: replace placeholder with actual widget.
   - Handle errors, emit state.

### Example: addMessage action flow

1. **onExecuteStart**:
   - If message has apiCall: execute it first (in AddMessageAction.execute()).
   - If not sentByClient: insert loading placeholder.
   - Emit state with placeholder added.
   - smartScrollToBottom() to keep user near message.

2. **execute (AddMessageAction.execute())**:
   - Resolve message config (template keys → actual values).
   - Build message widget via cubit.miFactory.build().
   - Append to ${_MESSAGES} data array.
   - Store resolvedMessage and widget in action object.

3. **onExecuteEnd**:
   - Replace placeholder with actual widget.
   - For non-client messages: wait for delay (400ms default).
   - Update message['loaded'] = true.
   - Emit state with actual widget.
   - slowScrollToBottom() to animate user to new message.
   - updateSeenOffset() to track scroll position.

### Error handling in execute()

If AddMessageAction encounters an error:
- Catches MiException.
- Checks action['errorHandling'][errorCode].
- Stores errorAction and errorData in the action object.
- Returns data unchanged.

In onExecuteEnd:
- Checks if messageUI is null (action failed).
- Calls removeLastLoadingMessage().
- Dispatches errorAction or defaultErrorAction.
- Throws DoNothingException (prevents downstream errors).

---

## Message rendering and widgets

### Message index and identity

Each message in ${_MESSAGES} gets an auto-assigned index:
```dart
int index = messages.length;
message['index'] = index;
```

This index is used to:
- Key message widgets (for efficient rebuilds).
- Access message-specific data (${_MESSAGES[0]}, ${_MESSAGES[0].text}).
- Mark messages as active/inactive (updateInactiveIndex).

### Widget tree structure

```
ChatPage
├── ChatPageLayout
│   ├── ChatHeader
│   ├── ListView (scrollable)
│   │   └── For each message in state.messages
│   │       └── [Rendered widget] (e.g., Message, ActionMessage, etc.)
│   └── Bottom of the page
│       ├── ChatController (text field)
│       └── Suggestions pills
```

Each message widget is pre-built (via factory) and stored in state.messages list. Rebuilding the list re-renders all messages.

### Active flag and interaction

Every message gets an `active` flag in buildCard():

```dart
bool checkIfActive() {
  int inactiveIndex = (cubit as ChatCubit?)?.getInactiveIndex() ?? 0;
  return (index ?? 0) > inactiveIndex;
}
```

If inactive:
- Card tap does nothing.
- Form fields are disabled.
- Message is still visible (read-only mode).

---

## Scroll management

### Tracking: seenOffset and updateSeenOffset()

```dart
double seenOffset = 0;  // Instance variable on ChatCubit

void updateSeenOffset() {
  double? maxOffset;
  if (scrollController.hasClients == true) {
    maxOffset = scrollController.position.maxScrollExtent;
  }
  if (maxOffset != null) {
    seenOffset = maxOffset;
  }
}
```

The cubit tracks the max scroll position reached. This distinguishes "new" content (below seenOffset) from "old" content (above it).

### smartScrollToBottom() — intelligent scroll

```dart
void smartScrollToBottom() {
  if (scrollController.hasClients == false) return;
  
  double offset = scrollController.offset;        // Current position
  double maxOffset = scrollController.position.maxScrollExtent;
  double threshold = scrollController.position.viewportDimension;  // Screen height
  
  if (maxOffset != 0 && seenOffset != 0) {
    if ((maxOffset - seenOffset) < threshold) {
      // User was near bottom → scroll to new message
      scrollToBottom();
    } else if ((seenOffset + threshold) != offset) {
      // User was scrolled up → keep them at that view
      scrollToOffset(seenOffset + threshold);
    }
  }
}
```

Logic:
- If user is within one viewport height of the bottom → scroll to bottom.
- If user scrolled up → keep them at their last position (but adjust for new content).
- If chat is empty → do nothing.

### slowScrollToBottom() — animated scroll

```dart
Future<void> slowScrollToBottom() async {
  double offset = scrollController.offset;
  double maxOffset = scrollController.position.maxScrollExtent;
  
  if ((maxOffset - offset) > 300) {
    // Far away: duration scales with distance
    await scrollController.animateTo(maxOffset,
      duration: Duration(milliseconds: (((maxOffset - offset) / 4)).round()),
      curve: Curves.easeIn);
  } else {
    // Close: snap quickly
    await scrollController.animateTo(maxOffset,
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate);
  }
  updateSeenOffset();
}
```

Smooth animation with duration scaled to distance:
- Far (>300px): slower animation (allows user to see messages appear).
- Close (<300px): fast snap.

---

## Text field and input handling

### Text field state

Stored in `${_TEXT_FIELD_PROPS}` and controlled by TextEditingController:

```dart
final TextEditingController chatController = TextEditingController();

// In state.data:
{
  "label": "Message",
  "value": "${message}",             // Where input is stored
  "validationRegex": null,
  "validationMessage": "Invalid",
  "nextAction": { ... }              // What to do on send
}
```

### handleTextInput(imageStorageKey) — user hit send

1. **Get current input and images**:
   ```dart
   String inputText = chatController.text;
   List images = getData(key: storageKey, widgetArgs: storageWidgetArgs) ?? [];
   ```

2. **Validate** (if regex is set):
   ```dart
   if (resolvedValidationRegex != null) {
     RegExp regExp = RegExp(resolvedValidationRegex);
     if (!regExp.hasMatch(inputText)) {
       // Show validation error, DON'T trigger nextAction
       return;
     }
   }
   ```

3. **Send message and trigger action**:
   ```dart
   invokeAction(
     action: [
       { "actionType": "clearSuggestions" },
       { "actionType": "updateData", "key": textFieldValueKey, "value": inputText },
       { "actionType": "clearTextField" },
       { "actionType": "addMessage", "message": {
           "component": "message",
           "text": inputText,
           "sentByClient": true,
           "images": images,
         }
       },
       { "actionType": "updateData", "key": storageKey, "value": [] },  // Clear images
       textFieldNextAction,  // API call or other action
     ],
     widgetArgs: storageWidgetArgs ?? {},
   );
   ```

4. **Clear UI**:
   - chatController.clear()
   - focusNode.unfocus()
   - Images cleared from storage
   - Suggestions cleared

---

## Notification streaming

### Subscribing

If `buildOnChatActions: true`:

```dart
_notificationSubscription = notificationRepository!.stream.listen(handleNotification);
```

Each notification has:
```
{
  messageId: unique_key,
  data: { "message": "text", "component": "message", ... },
  metaData: {
    chatActions: [
      { "actionType": "addMessage", "message": {...} },
      { "actionType": "setSuggestions", "suggestions": [...] }
    ]
  }
}
```

### handleNotification(event)

```dart
void handleNotification(MiNotification event) async {
  try {
    Map? resolvedData = jsonDecode(event.data?["data"]);
    Map? resolvedMetaData = jsonDecode(event.data?["metaData"]);
    
    // Store the message data by messageId
    updateData(
      key: "${${event.messageId}}",
      value: resolvedData,
      widgetArgs: {},
    );
    
    // Dispatch the actions
    Map widgetArgs = { "keys": ["\${${event.messageId}}"] };
    invokeAction(
      action: resolvedMetaData?["chatActions"],
      widgetArgs: widgetArgs,
    );
  } catch (_) {}
}
```

This allows the backend to stream messages into the chat without polling.

---

## Updating message data

### getMessageData() and updateMessageData()

```dart
dynamic getMessageData({ required int index, String? key, Map widgetArgs = {} }) {
  return getData(key: getMessageDataKey(index: index, key: key), widgetArgs: widgetArgs);
}

void updateMessageData({ required int index, String key, required dynamic value, Map widgetArgs = {} }) {
  updateData(key: getMessageDataKey(index: index, key: key), value: value, widgetArgs: widgetArgs);
}

String getMessageDataKey({ required int index, String? key }) {
  if (key == null) return "\${_MESSAGES[$index]}";
  return "\${_MESSAGES[$index].$key}";
}
```

Convenience methods for accessing message-scoped data:
- updateMessageData(index: 0, key: "text", value: "Updated") → updates ${_MESSAGES[0].text}
- getMessageData(index: 0, key: "loaded") → reads ${_MESSAGES[0].loaded}
