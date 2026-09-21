# What is Chat?

The Chat feature is a **JSON-driven UI component system** for building interactive, conversation-like interfaces. A host app defines chat pages in JSON; the Chat engine interprets those definitions and renders a series of **message types** — text messages, product cards, order summaries, image galleries, address pickers, and more.

## What is it for?

Chat powers **conversational flows**:
- **Guided ordering**: show product cards, capture address, display order summary, request payment.
- **Multi-step forms**: collect input via text fields with validation, suggestions, and progression rules.
- **Real-time notifications**: stream messages and state updates from a backend via webhooks.
- **Rich data displays**: render orders, merchant info, categories, or custom UI layouts.

## Key design goals

1. **JSON configuration**: Pages, messages, and workflows are expressed as JSON—no native code required for most flows.
2. **Message types, not rigid templates**: Each message type (Product, Order, Address, etc.) is a reusable component that host apps can wire up independently.
3. **Action-driven state**: User interactions (taps, text input, suggestions) trigger **actions** that update the Chat state, send API calls, or route to other pages.
4. **Scrolling and focus control**: Chat intelligently manages scroll position and text field focus so the UI feels responsive.
5. **Extensible**: Host apps can subclass ChatCubit and add custom actions and message types without modifying meye itself.

## What you'll use it for

Host apps (like a merchant mobile app) will:
- Define `chat.json` pages in their `app_config/routes` folder.
- Register custom actions and repositories that the Chat cubit will dispatch.
- Define custom message types for domain-specific UI (e.g., a vendor-specific order card).
- Optionally subscribe to real-time notifications to stream messages into the chat.

The Chat framework handles rendering, scroll management, suggestion pills, input validation, and state synchronization—you just define the flow.
