# Chat Feature

Dynamic, flow-based chat UI powered by JSON-driven actions and state management. The chat system builds messages from action directives, manages user suggestions and text input, and handles real-time message updates via notifications. Architecture: **ChatCubit** (action dispatch, scroll/focus management), **ChatState** (holds rendered message widgets + state data), **Actions** (AddMessage, SetTextField, SetSuggestions, etc.), **Helpers** (CardUI styling, message utilities), and **Message UI Components** (16 message types: text, image, cards, products, orders, etc.).

Refer to **cubit-and-actions.md** for cubit methods and action reference, **ui-shell.md** for ChatPage layout, and **message-types/INDEX.md** for the 16 message component types.
