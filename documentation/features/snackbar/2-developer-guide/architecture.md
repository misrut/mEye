# Snackbar & Toast — Architecture

## File structure

```
lib/src/features/snackbar/
├── actions/
│   ├── ShowSnackbar.dart         # Direct snackbar action
│   └── ThrowSnackBarError.dart   # Error throwing action
├── repositories/
│   └── SnackbarRepository.dart   # Stream manager
└── ui/
    ├── MiSnackBar.dart           # UI helper
    └── SnackbarListener.dart     # Stream listener widget
```

5 files total: 2 actions, 1 repository, 2 UI components.

## ShowSnackbarAction

**File:** `actions/ShowSnackbar.dart`

Direct action that shows a SnackBar immediately:

```dart
@override
Future<Map> execute(
  MiCubit cubit,
  Map? widgetArgs,
  Map action,
  Map data,
) async {
  String? message = resolve(action['message'], cubit, data, widgetArgs);
  if (message != null) {
    Color? Function(String?) resolveColor = cubit.themeRepository.helper.get;
    
    // Clear previous snackbars
    ScaffoldMessenger.of(cubit.context).clearSnackBars();
    
    // Build SnackBar with resolved colors
    ScaffoldMessenger.of(cubit.context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontSize: action['fontSize'] ?? 16,
            color: resolveColor(action['textColor']) ?? Colors.black,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: resolveColor(action['backgroundColor']) ?? Colors.white,
        duration: action['duration'] ?? const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: action['actionButton'] != null
            ? SnackBarAction(
                label: action['actionButton']['label'] ?? 'OK',
                textColor: resolveColor(action['actionButton']['textColor'] ?? 'primary'),
                onPressed: () {
                  cubit.invokeAction(
                      action: action['actionButton']['action'],
                      widgetArgs: widgetArgs);
                },
              )
            : null,
      ),
    );
  }
  return data;
}
```

**Type key:** `"showSnackbar"`

**Features:**
- Resolves message from action/data/widgetArgs.
- Resolves colors via theme helper; defaults to white/black if not found.
- Optional action button; tapping invokes custom action.
- Floating behavior; auto-dismisses after duration.

## ThrowSnackBarError

**File:** `actions/ThrowSnackBarError.dart`

Action that throws `SnackbarException`:

```dart
@override
Future<Map> execute(
  MiCubit cubit,
  Map? widgetArgs,
  Map action,
  Map data,
) async {
  String? errorCode = action['errorCode'] ?? 'UI-002';
  String? errorMessage = action['message'];
  Object? errorData = action['data'];
  
  if (errorMessage != null) {
    throw SnackbarException(
        errorCode: errorCode,
        message: errorMessage,
        data: errorData);
  }
  return data;
}
```

**Type key:** `"throwSnackBarError"`

**Features:**
- Throws `SnackbarException` with errorCode, message, and optional context data.
- Silent if message is null.
- Exception caught by app error handlers; typically shown via stream mode.

## SnackbarRepository

**File:** `repositories/SnackbarRepository.dart`

Broadcast stream manager:

```dart
class SnackbarRepository {
  final _controller = StreamController<Map?>.broadcast();
  Map? _snackbar;

  Stream<Map?> get snackbarStream => _controller.stream;
  Map? get snackbar => _snackbar;

  void init() {
    _controller.sink.add(null);  // Emit null on startup
  }

  void showSnackbar({required Map snackbar}) {
    _snackbar = snackbar;
    _controller.sink.add(_snackbar);
  }

  void removeSnackbar() {
    _snackbar = null;
    _controller.sink.add(_snackbar);
  }
}
```

**Usage:**
- `snackbarRepository.showSnackbar({message: "...", duration: 3000, ...})` — emit to stream.
- `snackbarRepository.removeSnackbar()` — emit null (dismiss all).
- `snackbarRepository.snackbarStream` — subscribe to notifications.

**Broadcast vs. normal stream:** Broadcast allows multiple listeners; recommended for app-level notifications.

## SnackbarListener

**File:** `ui/SnackbarListener.dart`

StreamBuilder widget that listens to snackbar stream:

```dart
@override
Widget build(BuildContext context) {
  return StreamBuilder<Map?>(
    stream: snackbarRepository.snackbarStream,
    builder: (context, snapshot) {
      if (snapshot.hasData && snapshot.data != null) {
        // Show snackbar non-blocking via callback
        WidgetsBinding.instance.addPostFrameCallback((_) {
          MiSnackBar.showErrorSnackBar(cubit, snapshot.data!['message']);
        });
      }
      return child;
    },
  );
}
```

**Features:**
- Wraps app tree; listens to all snackbar events.
- Non-blocking: uses `addPostFrameCallback()` to avoid frame blocking.
- Passes message to `MiSnackBar.showErrorSnackBar()`.

**Usage:**
```dart
MaterialApp(
  home: SnackbarListener(
    child: MyApp(),
  ),
)
```

## MiSnackBar

**File:** `ui/MiSnackBar.dart`

UI helper with static method:

```dart
static Future<void> showErrorSnackBar(MiCubit cubit, String message) {
  return ScaffoldMessenger.of(cubit.context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
      // ... other settings
    ),
  );
}
```

**Usage:**
```dart
MiSnackBar.showErrorSnackBar(cubit, "Error occurred");
```

Typically called by `SnackbarListener` on stream update.

## Integration flow

1. **App initialization:**
   - Register `ShowSnackbarAction` and `ThrowSnackBarError` in MiFactory.
   - Create `SnackbarRepository` singleton.
   - Wrap app with `SnackbarListener(child: MyApp())`.

2. **Direct snackbar:**
   - Action fires: `{actionType: "showSnackbar", message: "...", ...}`.
   - `ShowSnackbarAction.execute()` shows via `ScaffoldMessenger`.

3. **Error snackbar:**
   - Action throws: `{actionType: "throwSnackBarError", message: "...", errorCode: "..."}`.
   - Error handler catches `SnackbarException`.
   - Handler calls `snackbarRepository.showSnackbar()`.
   - `SnackbarListener` receives on stream.
   - Shows via `MiSnackBar.showErrorSnackBar()`.

## Theme integration

Colors resolved via:
```dart
Color? Function(String?) resolveColor = cubit.themeRepository.helper.get;
Color backgroundColor = resolveColor(action['backgroundColor']) ?? Colors.white;
```

If theme key not found, returns null; then fallback applies (white/black).
