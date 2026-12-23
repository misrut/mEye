# Chat Cubit & Actions

## ChatCubit

Core state machine and action dispatcher for chat flows.

**Location:** `lib/src/features/chat/cubit/ChatCubit.dart`

- Extends `MiCubit<ChatState>`; manages messages list, suggestions, text input, scroll/focus
- `chatController`, `scrollController`, `focusNode` — UI-bound controllers for text, scroll, and keyboard focus
- `init()` — sets up initial state, subscribes to notifications if `buildOnChatActions` enabled, runs "init" action
- `handleTextInput()` — validates text against regex, clears uploaded images, routes to `textFieldNextAction`
- `addLoadingMessage()`, `removeLastLoadingMessage()` — insert/remove empty message placeholder during API calls
- `smartScrollToBottom()`, `scrollToPosition()` — auto-scroll to bottom or offset based on seen position
- `onExecuteStart()`, `onExecuteEnd()` — pre/post hooks for action execution; handles loading UI for AddMessage and ApiCall actions
- `selectSuggestion()` — routes suggestion click to SelectSuggestionAction
- `getMessageData()`, `updateMessageData()` — get/update individual message fields by index
- `getAdditionalActionProcessors()`, `getAdditionalBuilders()` — extension points for subclass chat types

## ChatState

Chat-specific state structure.

**Location:** `lib/src/features/chat/cubit/ChatState.dart`

- `messages: List<Widget>` — rendered message widgets built from JSON action configs
- Inherits `data`, `uiConfig`, `pageArgs`, `updates` from `MiState`; `copyWith()` returns new ChatState
- `init()` factory — returns initial state with empty messages and loading page state

## AddMessage

Add a message to chat (client or server, text/images/components).

**Location:** `lib/src/features/chat/actions/AddMessage.dart`

**actionType key:** `"addMessage"`

- `message` — resolved message map with component type, text, images, `sentByClient` flag
- `apiCall` (optional) — API action executed before message add; error code branches to `errorHandling`
- `delay` (default 400ms for server messages) — stagger server message display
- `canUpdate` flag — if false, resolves string values (e.g., `"${key}"`) to state data
- Builds message widget via `cubit.miFactory.build()`; adds placeholder to messages list; removes loading message if successful
- **Gotcha:** if build fails or API errors, removes loading message and triggers error action (or default error message); client messages scroll immediately, server messages scroll after delay

## SetTextField

Configure text input field (label, validation, next action, focus).

**Location:** `lib/src/features/chat/actions/SetTextField.dart`

**actionType key:** `"setTextField"`

- `label`, `value` (state key), `validationRegex`, `validationMessage` — field config
- `nextAction` — action to invoke on text submit (set to `null` to block submit)
- `focus: true` — requests focus on text field after 600ms delay, scrolls to bottom after 1s
- Updates `${_TEXT_FIELD_PROPS}` state key with props map

## SetSuggestions

Show suggestion buttons below text input.

**Location:** `lib/src/features/chat/actions/SetSuggestions.dart`

**actionType key:** `"setSuggestions"`

- `suggestions` — array of `{text, action, ...}` objects
- Each suggestion on click invokes its `action` via SelectSuggestion action
- Updates `${_SUGGESTIONS}` state key

## SelectSuggestion

Route suggestion click: clear text & suggestions, execute suggestion action.

**Location:** `lib/src/features/chat/actions/SelectSuggestion.dart`

**actionType key:** `"selectSuggestion"`

- `action` — action to invoke (resolved from suggestion)
- Clears text field and suggestions, then executes action as an action chain

## ClearSuggestions

Clear all suggestion buttons.

**Location:** `lib/src/features/chat/actions/ClearSuggestions.dart`

**actionType key:** `"clearSuggestions"`

- No params; sets `${_SUGGESTIONS}` to empty array
- Called automatically by SelectSuggestion and text input flow

## ClearTextField

Reset text field to default (empty label, null value, no validation, no next action).

**Location:** `lib/src/features/chat/actions/ClearTextField.dart`

**actionType key:** `"clearTextField"`

- No params; resets `${_TEXT_FIELD_PROPS}` to defaults
- Called by SelectSuggestion, InFlow, and handleTextInput

## InFlow

Send user message with optional image (text + image combo or image-only).

**Location:** `lib/src/features/chat/actions/InFlow.dart`

**actionType key:** `"inFlow"`

- `inputMessage` (optional) — text to send as client message
- `image` or `imageUrl` — single image path or array of image maps; normalizes strings to `{s3Path, state: 'uploaded'}`
- `nextAction` — action to chain after message
- Clears text field & suggestions, adds message(s), clears uploaded image storage, chains next action
- **Gotcha:** backward-compatible; supports imageUrl (deprecated), stringified arrays, and list of image maps; clears one of several possible storage keys (`uploadedImages`, `_UPLOADED_IMAGES`, etc.)

## UpdateInactiveIndex

Set the "inactive" message index (track last scrolled-to user message).

**Location:** `lib/src/features/chat/actions/UpdateInactiveIndex.dart`

**actionType key:** `"updateInactiveIndex"`

- `index` — message index (usually previous message index)
- Sets `${_INACTIVE_INDEX}` state key; used to determine smart scroll behavior

## ChatMessageHelper

Placeholder helper for message utilities (currently empty).

**Location:** `lib/src/features/chat/helpers/ChatMessageHelper.dart`

- Stub class; no methods yet; reserved for future message formatting or transformation logic

## ChatMessageCardHelper

Styling and border config for card-based message components.

**Location:** `lib/src/features/chat/helpers/ChatMessageCardHelper.dart`

- `cardColor()`, `onCardColor()` — returns theme color key ('white'/'disabled', 'primary'/'disabled') based on active state
- `cardShadow` — returns CustomTheme.shadow200
- `cardBorder()` — returns border based on active/inactive state (strokeAlign outside/inside, primary/neutral colors)
- `cardPadding` — EdgeInsets.all(12)
- `cardAlignment` — Alignment.centerLeft
