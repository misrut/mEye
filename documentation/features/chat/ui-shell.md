# Chat UI Shell

## ChatPage

Entry point widget for the chat feature.

**Location:** `lib/src/features/chat/ui/ChatPage.dart`

- Stateful wrapper that initializes `ChatCubit` in `initState()`
- Accepts `uiConfig` (JSON string) and `pageArgs` (Map) as constructor params
- Delegates rendering to `MiPage<ChatCubit, ChatState>` with cubit and merged pageArgs
- **Gotcha:** merges `widget.uiConfig` into `pageArgs['json']` if not already set; `uiConfig` string parsed by MiPage/MiFactory downstream
