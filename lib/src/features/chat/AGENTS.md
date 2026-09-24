# Chat Feature — conventions & sync-set

Load when: editing the chat feature — ChatCubit/ChatState, chat actions, or any message-type UI component.

## Conventions

Skim **documentation/features/chat/overview.md** and **message-types/index.md** first for the overview. The pattern for chat message types is:

- **[Type].dart** — widget displaying the message
- **[Type]Builder.dart** — builder implementing `IMiWidgetBuilder`, resolves config and instantiates the widget
  - Each builder defines `static const componentName = 'xyz'` (the factory dispatch key)
  - Many also define `static const componentTypeName = 'abc'` (for routing via message/card type dispatch)
- **[Type]Card.dart** (optional) — specialized card-only rendering when the message appears inside a card container

Builders are registered in **ChatCubit.getAdditionalBuilders()** (line 116–141 in `lib/src/features/chat/cubit/ChatCubit.dart`). ChatCubit also defines chat-specific actions in **getAdditionalActionProcessors()** (line 91–108). See **documentation/features/chat/cubit-and-actions.md** for action reference and ChatCubit API.

## Dispatch points

Two routers dispatch messages by type:

1. **MessageBuilder.dart** — routes based on `component['messageType']` using each builder's `componentTypeName`; handles 11 message types (text, product, action, etc.). Falls back to `Message` widget if no match.

2. **ChatMessageCardBuilder.dart** — routes based on `component['cardType']`; handles 4 card types (product, largeCard, custom, imageUpload). Returns SizedBox.shrink() if no match.

Reference docs: **documentation/features/chat/overview.md** | **cubit-and-actions.md** | **ui-shell.md** | **message-types/index.md**

## Sync-set — when you add a new chat message type, update ALL of these

**MANDATORY** — keep in lockstep (verify by tracing real files):

- [ ] Create **lib/src/features/chat/ui/messages/[Type]/[Type].dart** widget
- [ ] Create **lib/src/features/chat/ui/messages/[Type]/[Type]Builder.dart** with:
  - `static const componentName = 'xyz'` (lowercase factory key — e.g., 'productMessage')
  - `static const componentTypeName = 'abc'` (dispatch key — e.g., 'product') if the type needs to be routed by MessageBuilder or ChatMessageCardBuilder
- [ ] Create **[Type]Card.dart** and **[Type]CardBuilder.dart** (optional) if this type needs a card-specific variant (check ProductMessage, ImageUploadMessage, OrderMessage for examples of when cards ARE used)
- [ ] Register **[Type]Builder** in ChatCubit.getAdditionalBuilders() map (lib/src/features/chat/cubit/ChatCubit.dart, line 116)
- [ ] If the builder has `componentTypeName` and should dispatch from a message component: add case to **MessageBuilder.dart** switch (line 35+)
- [ ] If the builder has `componentTypeName` and should dispatch from a card container: add case to **ChatMessageCardBuilder.dart** switch (line 22+)
- [ ] Add documentation row to **documentation/features/chat/message-types/index.md** with Message Type, Purpose columns
- [ ] Create **documentation/features/chat/message-types/[Type].md** — reference doc with config fields, props, usage examples (copy structure from existing files like ProductMessage.md)
- [ ] (Chat never adds actions or state keys) — message types are fully data-driven; no ChatCubit method or ChatState field needed per-type
