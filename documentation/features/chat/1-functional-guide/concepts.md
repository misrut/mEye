# Concepts

Key terms and structures in the Chat system.

---

## Messages

A **message** is a single unit displayed in the chat. Each message has:
- **component** (string): message type — `"message"`, `"product"`, `"order"`, `"image"`, etc.
- **text** (string, optional): body text.
- **images** (list, optional): URLs of images to display inline.
- **data** (object, optional): structured data (products, orders, etc.) to render as cards.
- **sentByClient** (boolean): if true, message is right-aligned (user message); if false or omitted, left-aligned (bot message).
- **delay** (milliseconds, optional): how long to wait before displaying the message (default 400ms for bot messages).
- **index** (integer, auto-assigned): the message's position in the chat.

---

## Message types

Each component type has a dedicated UI:

| Type | Purpose |
|---|---|
| `message` | Plain text with optional images and action buttons |
| `product` | Product card with image, price, add-to-cart button |
| `order` | Order status and payment options |
| `orderSummary` | Cart/receipt summary with line items and totals |
| `image` | Image gallery (single or grid) |
| `imageUpload` | File picker + S3 upload UI |
| `address` | Address selection UI |
| `category` | Category/menu navigation cards |
| `merchant` | Merchant info (logo, name, address) |
| `action` | Buttons/quick-reply options in a grid |
| `collapsibleGroup` | Expandable list of items |
| `customCard` | Custom-rendered card (host-app-defined) |
| `largeCard` | Large container with nested child components |
| `smallCard` | Simple 3-line card with tap action |
| `chatMessageCard` | Base card container (internal) |
| `chatMessageCardList` | List of cards (internal) |

---

## State and data

The **Chat state** holds:
- **messages** (list of widgets): the rendered message UI tree, built from message objects in data.
- **data** (object): raw JSON data, including:
  - `${_MESSAGES}`: array of message configs, each resolved into a widget.
  - `${_SUGGESTIONS}`: pills/buttons displayed below the text field.
  - `${_TEXT_FIELD_PROPS}`: text field label, validation regex, next action.
  - `${message}`: the last user input text.
  - Custom data keys for each message (e.g., `${_MESSAGES[0].text}`, `${_MESSAGES[0].data}`).

---

## Actions

An **action** is a JSON object that tells the Chat cubit to do something:
```json
{
  "actionType": "addMessage",
  "message": { "component": "message", "text": "Hello!" }
}
```

Common action types:
- `addMessage`: append a message to the chat.
- `setSuggestions`: show pills below the text field.
- `setTextField`: configure the text field (label, validation, next action).
- `clearTextField`: reset the text field and clear suggestions.
- `selectSuggestion`: user tapped a suggestion pill.
- `updateData`: set a data value (state synchronization).
- `inFlow`: mark completion of a flow step (e.g., "orderPlaced").
- `scrollToMessage`: jump scroll to a specific message.
- `updateInactiveIndex`: mark older messages as "seen" (disables interaction).

Actions can include:
- **apiCall** (nested action): execute an API call and use the response to resolve message fields.
- **errorHandling** (object): map error codes to fallback actions.
- **validationRegex** / **validationMessage**: regex-based input validation with user-friendly errors.

---

## Suggestions

**Suggestions** are pills/buttons displayed at the bottom of the text field. Tapping one is equivalent to sending that text + triggering the associated action.

```json
{
  "actionType": "setSuggestions",
  "suggestions": [
    {
      "text": "Yes",
      "action": { "actionType": "addMessage", "message": {...} }
    },
    {
      "text": "No",
      "action": { "actionType": "addMessage", "message": {...} }
    }
  ]
}
```

---

## Text field and input

The text field is configured via `${_TEXT_FIELD_PROPS}`:
- **label**: placeholder text.
- **value**: the data key where input is stored (e.g., `${message}`).
- **nextAction**: what to do when user hits send; if null, send is disabled.
- **validationRegex**: optional regex to validate input before sending.
- **validationMessage**: error message if validation fails.

When the user hits send, the handleTextInput() method:
1. Validates the input against the regex (if set).
2. Sends a message with the text and any attached images.
3. Triggers the nextAction (often an API call or flow routing).
4. Clears the text field and suggestions.

---

## Widget args and scoping

**Widget args** control data scoping: which part of the state tree is visible to a component.
- `{ "keys": ["${_MESSAGES}", "${[0]}", "${data}"] }`: look up data inside message 0's data object.
- `null` or `{}`: global scope (top-level state.data).

This allows nested messages to reference their own data without polluting the global state.

---

## Scroll management

The Chat cubit manages scroll position intelligently:
- **smartScrollToBottom()**: scroll to bottom only if user was already near bottom; otherwise, keep user's scroll position.
- **slowScrollToBottom()**: smoothly animate to bottom with duration based on distance.
- **updateSeenOffset()**: track the last scroll position to distinguish "new" from "old" messages.
- **scrollToPosition()**:jump to 'top', 'middle', or 'bottom' (30%, 65%, or 100% of scroll height).
- **updateInactiveIndex()**: mark messages below a threshold as "inactive" so they don't respond to taps.

---

## Notifications and streaming

If the page config includes `buildOnChatActions: true`, the Chat cubit subscribes to a notification stream. Each notification includes:
- **messageId**: unique key for the message in state.
- **data**: JSON payload to render (resolved into a message).
- **metaData.chatActions**: actions to dispatch after the message is added.

This powers real-time chat updates from a backend webhook or notification service.
