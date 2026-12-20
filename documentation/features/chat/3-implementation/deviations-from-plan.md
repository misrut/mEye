# Deviations and gotchas

Known inconsistencies, stubs, and workarounds in the Chat implementation.

---

## Naming inconsistencies

### Web-only event listeners

In ChatCubit.init(), there are web-specific event listeners for tab visibility and window focus:

```dart
if (kIsWeb) {
  html.window.addEventListener('flutter-tab-hidden', (event) {});
  html.window.addEventListener('flutter-tab-visible', (event) {
    focusNode.unfocus();  // Unfocus on tab visible
  });
  html.window.addEventListener('flutter-window-blur', (event) {});
  html.window.addEventListener('flutter-window-focus', (event) {
    focusNode.unfocus();  // Unfocus on window focus
  });
}
```

These listeners don't do much currently (most are empty handlers). The intent seems to be managing focus state on web, but implementation is incomplete.

---

## TODO and incomplete features

### CollapsibleGroupCard constructs ProductMessageCard directly (unresolved after the move)

`lib/src/features/chat/ui/messages/CollapsibleGroupMessage/CollapsibleGroupCard.dart` builds each child product as `ProductMessageCard(...)` with raw `data` and `ParamDeprecated` action/flags. `ProductMessageCard` now lives in misrut_commerce, so the import is broken until this is resolved. Routing it through `factory.resolve({'component': 'productMessageCard', ...})` is not equivalent: `ProductMessageCardBuilder` wraps `data` in a `ParamDeprecated`, while the card reads `data` raw. The builder path also needs the misrut extension to register `productMessageCard`. Fix needs a decision: a new extension hook, or a card-level builder that takes raw data.

### Sender avatar comes from the `chat.defaultSenderAvatarUrl` setting

In Message.dart the sender avatar is read from the extension setting, not from the `profilePhoto` param:

```dart
if (resolveParam(profilePhoto) != null)
  Container(
    // ...
    child: MiNetworkImage.internal(
      // imageUrl: resolveParam(profilePhoto),  // SHOULD use this
      imageUrl: MiExtensionRegistry.setting('chat.defaultSenderAvatarUrl'),
    ),
  )
```

**Issue**: The profilePhoto parameter is accepted but ignored. The avatar is the installed extension's `chat.defaultSenderAvatarUrl` setting. The misrut package registers `https://www.misrut.com//mrimg/misrut_logo.png`. When no extension sets it, the avatar image gets a null URL and renders nothing.

**Workaround**: Register your own value in `MiExtension.settings` under `chat.defaultSenderAvatarUrl`, or subclass Message and override this line.

### Comment in ChatCubit.init()

```dart
// updateData(key: seenOffsetKey, value: 0.toDouble(), widgetArgs: {});
```

Suggests seenOffsetKey was planned to be stored in state.data but is now tracked as cubit.seenOffset. This is fine (instance variable is simpler), but the dead code remains.

---

## Error handling edge cases

### DoNothingException and ValidationException

These exceptions are explicitly caught and ignored in handleError():

```dart
void handleError({required Object exception, StackTrace? stackTrace}) {
  if (exception is MiException) {
    if (exception is DoNothingException || exception is ValidationException) {
      return;  // Silently swallow
    }
  }
  // ... emit error message
}
```

This is intentional (DoNothingException is used to suppress error UI), but it can mask real issues. Make sure your custom actions don't use DoNothingException accidentally.

### Missing error code in errorHandling

If an action fails but there's no matching error code in errorHandling, defaultErrorAction is used:

```dart
// In AddMessageAction.execute():
if (errorHandling?[e.errorCode] != null) {
  action['errorAction'] = errorHandling![e.errorCode];
} else {
  // No match: will trigger defaultErrorAction later
}
```

The defaultErrorAction is a hardcoded "Whoops! Something went wrong!" message. Host apps should customize this in uiConfig.

---

## Scroll position tracking

### seenOffset is instance-variable only

```dart
double seenOffset = 0;  // On ChatCubit, not in state.data
```

This means:
- Scroll position is NOT persisted (lost if page rebuilds).
- Scroll position is NOT accessible to JSON actions (can't reference ${_SEEN_OFFSET} in JSON).

If you need to persist scroll position, subclass ChatCubit and override updateSeenOffset().

### smartScrollToBottom thresholds are hardcoded

```dart
if ((maxOffset - seenOffset) < threshold) {
  // threshold = scrollController.position.viewportDimension (screen height)
}
```

If you want different scroll behavior (e.g., always scroll, or scroll more aggressively), subclass and override smartScrollToBottom().

---

## Image upload path assumptions

### Multiple image storage key patterns

In Message._lookupS3UrlFromStorage(), there's a list of hardcoded image storage keys:

```dart
List<String> possibleKeys = [
  'uploadedImages',
  'CHAT_UPLOADED_IMAGES',
  '_UPLOADED_IMAGES',
  'UPLOADED_IMAGES',
];
```

The code tries all of them (and also searches state.data recursively). This is a workaround because:
- Different pages might use different storage keys.
- There's no single source of truth for where images are stored.

**Best practice**: Always use the same imageStorageKey in your cameraConfig and handleTextInput() calls.

### s3SignedUrl fallback parsing

```dart
String? s3SignedUrl = img['s3SignedUrl'];
if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
  try {
    String cleanUrl = s3SignedUrl.contains('?')
      ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
      : s3SignedUrl;
    return cleanUrl;
  } catch (e) {
    // Continue searching
  }
}
```

The code tries to parse signed URLs by stripping query parameters. If this fails, it silently continues. If your S3 setup uses non-standard signed URL formats, images may not display.

---

## Widget building and asset paths

### S3 base URL comes from the `chat.imageBaseUrl` setting

In Message._getImageUrl() as a last resort:

```dart
final imageBaseUrl = MiExtensionRegistry.setting('chat.imageBaseUrl');
if (imageBaseUrl != null && imageBaseUrl.isNotEmpty) {
  return '$imageBaseUrl/$s3Path';
}
```

The misrut package registers `https://misrut-menu-images-uat.s3.amazonaws.com` (no trailing slash). When the setting is unset, the code falls through to the signed-URL fallback.

**Fix**: Register your bucket base URL under `chat.imageBaseUrl`, or subclass Message and override _getImageUrl().

---

## Message type registration gaps

### 16 builders but 18 file pairs

The ChatCubit registers 16 builders (as listed in message-types/index.md), but there are more files:
- ChatMessageCard + ChatMessageCardBuilder (internal infrastructure)
- ChatMessageCardList + ChatMessageCardListBuilder (internal infrastructure)

These are base classes and shouldn't be used directly in JSON configs, but they're in the file tree, which can be confusing.

---

## State mutations and threading

### No concurrent action safety

The ChatCubit does not prevent concurrent action dispatch. If two actions try to update the same data key simultaneously, the last one wins (last write wins). This can cause data corruption in workflows with parallel API calls.

**Workaround**: Ensure your flow is linear (await each action before triggering the next).

---

## FocusNode and keyboard lifecycle

### Manual unfocus calls

```dart
focusNode.unfocus();  // Called in several places
```

This is straightforward, but there are no callbacks to know when the keyboard is actually dismissed. If your flow depends on keyboard state, you'll need to add custom listeners.

---

## Testing and mocking

### No built-in support for mocking notifications

The notification subscription is tied to notificationRepository. Testing requires either:
1. Mocking the repository.
2. Subclassing ChatCubit with a test repository.

There's no easy "sendTestNotification()" method on the cubit itself.

---

## Performance considerations

### All messages are pre-built widgets

```dart
List<Widget> messages;  // In ChatState
```

Every time a message is added, the entire message tree is rebuilt. For chats with 100+ messages, this can be slow. Consider:
1. Virtualizing the message list (rendering only visible messages).
2. Using ReorderableListView or similar if messages can be rearranged.

### Data copying on each update

```dart
updateData(key: "${_MESSAGES}", value: messagesState, widgetArgs: {});
emit(state.copyWith(messages: messages, data: data, updates: state.updates + 1));
```

Every update creates new lists/maps (copyWith and updateValue both copy). For large state trees, this can be expensive. Consider using immutable data structures or structural sharing libraries.

---

## Recommended practices

1. **Always use imageStorageKey**: be explicit about where images are stored.
2. **Subclass ChatCubit**: don't patch things in your actions; extend the cubit cleanly.
3. **Test scroll behavior**: smartScrollToBottom() logic is complex; verify it works for your UX.
4. **Validate early**: use validationRegex on text fields to fail fast.
5. **Custom message types**: don't force domain data into generic message types; create purpose-built types.
6. **Error handling**: always provide a defaultErrorAction in uiConfig; don't rely on built-in errors.
