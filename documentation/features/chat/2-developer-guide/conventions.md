# Conventions

Patterns and style rules used across Chat message types and builders.

---

## Message type naming

- **Message type** (component name in JSON): lowercase (e.g., `"product"`, `"order"`, `"address"`).
- **Dart class**: PascalCase (e.g., `ProductMessage`, `OrderMessage`).
- **Builder class**: [Type]Builder (e.g., `ProductMessageBuilder`).
- **Card class** (if separate): [Type]Card (e.g., `ProductMessageCard`).

---

## Parameter pattern (ParamDeprecated)

All message widget fields are **ParamDeprecated**:

```dart
final ParamDeprecated<String, String>? text;        // typed: String
final ParamDeprecated<bool, bool>? showButton;      // typed: bool
final ParamDeprecated? data;                        // untyped: any

// Resolve at build time:
String resolvedText = resolveParam(text);           // ParamDeprecated → String
bool resolvedButton = resolveParam(showButton) ?? false;
```

This allows:
- **Lazy resolution**: values are resolved only when the widget is built.
- **Template support**: if text is `"${product.name}"`, resolveParam() looks it up in state.data.
- **Inheritance**: subclasses inherit parameter resolution logic.

---

## Builder registration

Builders are registered in ChatCubit.getAdditionalBuilders():

```dart
Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
  return {
    MessageBuilder.componentName: const MessageBuilder(),
    ProductMessageBuilder.componentName: const ProductMessageBuilder(),
    OrderMessageBuilder.componentName: const OrderMessageBuilder(),
    // ... all 16 builders
  };
}
```

**componentName** must match the JSON component type:
```json
{ "component": "product", "data": { "name": "Apple" } }
// → ProductMessageBuilder.build() is called
```

---

## Base classes

### Message (base for text/image messages)
Extends MiStatelessWidgetDeprecated.

**Standard fields**:
- text, profilePhoto, actions, sentByClient, delay, maxLines, textStyle, images
- index (position in chat)

**Methods to override**:
- buildMessageBody(): render the text content.
- buildCards(): render action buttons or nested cards (optional).
- buildLoadingMessage(): placeholder while message loads (shows spinner).

**Flow**:
1. If loadWithDelay is true and not loaded, show buildLoadingMessage().
2. Otherwise, check if active (taps disabled if inactive).
3. Call buildMessage() → either buildMessageBody() or grid layout with images.

### ChatMessageCardList (base for card/list messages)
Extends Message.

**Used for**: Product, Order, Category, Action, CollapsibleGroup — messages that render data as cards in a grid/list.

**Key fields**:
- data (object or array): cards to render.
- crossAxisCount (int): number of columns (default 2).

**Methods to override**:
- getData(): extract the data array from the message config (or resolve from template).
- buildCard(data, widgetArgs, active): render a single card widget.

**Flow**:
1. getData() returns an array of items.
2. For each item, buildCard() is called.
3. Cards are laid out in a grid (crossAxisCount).

---

## Action execution lifecycle

When an action is dispatched (via cubit.invokeAction()):

1. **onExecuteStart(action)**: Pre-execution hook.
   - For addMessage: insert loading placeholder, smart scroll.
   - For clearTextField: reset text field props.
   - For clearSuggestions: clear suggestions list.

2. **resolveAction(action)**: Execute the action (calls MiAction.execute()).
   - For addMessage: resolve config, build widget, add to messages.
   - For apiCall: make HTTP request, store response.

3. **onExecuteEnd(action)**: Post-execution hook.
   - For addMessage: replace placeholder with actual widget, scroll.
   - For apiCall with error: emit defaultErrorAction.

If an error occurs, **handleError()** is called (unless it's DoNothingException or ValidationException).

---

## Data scoping with widget args

Each message component receives **widgetArgs** to control data visibility:

```dart
// Global scope: see all of state.data
buildCard(data, {}, active);

// Scoped scope: only see message[0].data
buildCard(data, {"keys": ["${_MESSAGES}", "${[0]}", "${data}"]}, active);
```

Inside buildCard():
- resolveParam(field): resolves against scoped data.
- cubit.getData(key, widgetArgs): looks up a template key in scoped data.

This prevents nested messages from polluting global state and allows reusable components.

---

## Active vs. inactive rendering

Every message widget receives an **active** flag:

```dart
bool checkIfActive() {
  int inactiveIndex = (cubit as ChatCubit?)?.getInactiveIndex() ?? 0;
  return (index ?? 0) > inactiveIndex;
}
```

If inactive:
- Message is still rendered and visible.
- Taps, button presses, and form inputs are ignored.
- Used to lock older messages after a flow progresses.

Example: after user confirms an order, all earlier messages (product cards, address form) become inactive. The latest order summary stays active.

---

## Image handling in Message

The base Message class supports **images** array:

```dart
{
  "component": "message",
  "text": "Here are some photos:",
  "images": [
    { "s3Path": "products/apple.jpg", "s3Url": "https://..." },
    { "s3Path": "products/banana.jpg", "s3Url": "https://..." }
  ]
}
```

Logic:
- Single image: full-width (up to 300px).
- 2 images: side by side (row).
- 3 images: 2 top, 1 bottom.
- 4+ images: grid.

Images are tappable → opens full-screen ImageViewDialog. URLs are resolved via _getImageUrl(), which prefers s3Url (public) but can look up from storage (${CHAT_UPLOADED_IMAGES}).

---

## Text field validation

Text field props include optional validation:

```json
{
  "actionType": "setTextField",
  "label": "Enter a number",
  "validationRegex": "^[0-9]+$",
  "validationMessage": "Please enter numbers only",
  "nextAction": { "actionType": "addMessage", "message": {...} }
}
```

In handleTextInput():
- If validationRegex is set, the input is tested.
- If it fails, a validation error message is shown (validationMessage).
- The nextAction is NOT triggered; user must fix and retry.

---

## State update patterns

### Direct data updates

```dart
updateData(key: "${_MESSAGES}", value: [...], widgetArgs: {});
```

Updates state.data and emits a new ChatState. Used by most actions.

### Message data updates

```dart
updateMessageData(index: 0, key: "text", value: "Updated", widgetArgs: {});
```

Shorthand for updateData with key "${_MESSAGES[0].text}".

### Widget emission

```dart
emit(state.copyWith(messages: [...], data: data, updates: state.updates + 1));
```

Explicitly emits a new ChatState. Increments updates counter to force UI rebuild.
