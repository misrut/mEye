# Repositories & Core Models

← [Implementation reference](README.md) · [Core hub](../INDEX.md)

Data access abstractions and immutable state models that form the foundation of mEye state management.

---

## Repository Interfaces

### IAppRepository (Abstract)

**Location:** `lib/src/core/repositories/IAppRepository.dart`

Contract for app-level configuration and status.

```dart
abstract class IAppRepository {
  Future<void> init();
  Future<void> ready();
  Future<void> updateStatus(AppStatus status);
  FutureOr<Map> getAppConfig();
  Stream<AppStatus> get statusStream;
}
```

---

### AppRepository (Concrete)

**Location:** `lib/src/core/repositories/AppRepository.dart`

Loads app config (from API or bundled) and emits status updates.

```dart
class AppRepository implements IAppRepository {
  FutureOr<Map> getAppConfig() { }
  // Config callback determines API vs. bundled JSON
}
```

**Gotcha:** No retry logic; callback determines fetch strategy.

---

### IUserRepository (Abstract)

**Location:** `lib/src/core/repositories/IUserRepository.dart`

Contract for user data management.

```dart
abstract class IUserRepository {
  Future<User?> getUserFromAPI();
  Future<void> setUser(User user);
  Future<void> clear();
  User? get user;
}
```

---

### MiUserRepository (Concrete)

**Location:** `lib/src/core/repositories/MiUserRepository.dart`

Fetches user from `/gl` API endpoint.

**Gotcha:** Only fetches if USER_ID already in storage; caches result in `_user`.

---

### APIRepository

**Location:** `lib/src/core/repositories/APIRepository.dart`

HTTP client wrapping Dio; manages tokens, base URLs, error logging.

**Key methods:**
- `post(path, data, headers)` — HTTP POST with token injection, error handling
- `updateToken(token)` — set bearer token
- `setTokenFromStorage()` — read token from encrypted storage
- `clear()` — reset state

**Gotcha:** 403 responses trigger `authRepository.signOut()`; all errors logged to crash reporter if provided.

---

### StorageRepository

**Location:** `lib/src/core/repositories/StorageRepository.dart`

Encrypted local storage via Flutter Secure Storage (platform-native encryption).

**Key methods:**
- `init()` — load keys to memory on startup
- `write(key, value)` — persist encrypted
- `get(key)` — async read from storage
- `readSync(key)` — fast in-memory read (from cache populated at `init()`)
- `delete(key)` — remove key

**Gotcha:** `readSync()` reads cache, not live storage; cache populated at `init()`.

---

### IMiReportingRepository (Abstract)

**Location:** `lib/src/core/repositories/IMiReportingRepository.dart`

Interface for crash/error reporting (pluggable: Crashlytics, Sentry, custom).

```dart
abstract class IMiReportingRepository {
  Future<void> reportError(exception, stackTrace, {fatal});
  void log(message);
}
```

Used by `APIRepository` to log errors if provided.

---

## Core State Models

### MiState

**Location:** `lib/src/core/cubit/MiState.dart`

Immutable state container holding runtime data, UI config, and page status.

```dart
class MiState extends Equatable {
  final Map data;                   // runtime state (user input, API response, computed)
  final Map uiConfig;               // JSON blueprint (components, actions)
  final Map? pageArgs;              // constructor args
  final Widget? ui;                 // built widget tree
  final PageState pageState;        // enum: loading, error, success, silent*, etc.
  final String? stateMessage;       // error msg or toast text
  final int updates;                // increment counter to force rebuilds
}
```

**Gotcha:** `updates` increments on every emit to force rebuilds (Equatable may short-circuit).

---

### PageState (Enum)

**Location:** `lib/src/core/models/PageState.dart`

Lifecycle status during initialization and interaction.

```dart
enum PageState {
  loading,        // show full-screen spinner
  silentLoading,  // update in background
  error,          // show error screen
  silentError,    // show snackbar, emit silentSuccess after 2s
  success,        // show normal content
  silentSuccess,  // no visual change
}
```

---

### ComponentConfig

**Location:** `lib/src/core/models/ComponentConfig.dart`

Bundle passed to widget builders.

```dart
class ComponentConfig {
  final Map config;           // JSON config for this component
  final MiCubit cubit;        // state manager reference
  final Map? widgetArgs;      // context from parent (list index, loop var)
}
```

---

### StateVariable

**Location:** `lib/src/core/models/StateVariable.dart`

Generic wrapper for widget internal state (not cubit state).

```dart
class StateVariable<T> {
  final String name;
  final T value;
  
  StateVariable(this.name, this.value);
}
```

Used by stateful widgets (e.g., collapsed/expanded toggle) instead of cubit state.

---

### Param

**Location:** `lib/src/core/models/Param.dart`

Type-safe widget parameter declaration.

```dart
class Param<T, E> {
  final String key;                          // param name
  final T? defaultValue;
  final T Function(E)? helper;               // transform function
  final bool nullable;
  final bool requiresBuild;
}
```

Declared by builders; enables type-safe param schemas while UI stays JSON.

---

### ParamDeprecated

**Location:** `lib/src/core/models/ParamDeprecated.dart`

Legacy parameter class. **Scheduled for removal by end February 2025.**

Do NOT use in new code; migrate to `Param` instead.

---

### User

**Location:** `lib/src/core/models/User.dart`

Immutable authenticated user model.

```dart
class User {
  final Map data;
  
  const User({required this.data});
  
  bool get isEmpty => data['USER_ID'] == null;
  String? get role => data['MERCH_ROLE'];
  String? get userId => data['USER_ID'];
  String? get merchId => data['MERCH_ID'];
  String? get userType => data['MERCH_USER_TYPE'];
}
```

**Gotcha:** `isEmpty` checks `USER_ID`; all fields from data map (no null safety guarantee).

---

### MiException

**Location:** `lib/src/core/models/MiException.dart`

Main exception class carrying error info.

```dart
class MiException {
  final String errorCode;
  final String message;
  final Map? data;
  
  MiException({
    required this.errorCode,
    required this.message,
    this.data,
  });
  
  factory MiException.somethingWentWrong() =>
    MiException(
      errorCode: 'INTERNAL-MIS-00',
      message: 'Something went wrong',
    );
}
```

Base for `ValidationException`, `SnackbarException`, `DoNothingException`.

---

## Exception Subclasses

### ValidationException

**Location:** `lib/src/core/exception/ValidationException.dart`

Thrown on form validation failure.

- errorCode: 'UI-003'
- `MiCubit.handleError()` emits no state change (validators already showed UI)

---

### SnackbarException

**Location:** `lib/src/core/exception/SnackbarException.dart`

Thrown to display error toast.

- errorCode: 'UI-002' (if not supplied)
- `MiCubit.handleError()` emits `silentError`, shows snackbar, then `silentSuccess` after 2s

---

### DoNothingException

**Location:** `lib/src/core/exception/DoNothingException.dart`

Thrown to silently halt.

- errorCode: 'UI-000'
- message: 'Do Nothing'
- `MiCubit.handleError()` emits no state change; action chain stops

---

## Exception Handling

### IMiExceptionHandler (Abstract)

**Location:** `lib/src/core/exception/IMiExceptionHandler.dart`

Decouples API response parsing from any specific format.

```dart
abstract class IMiExceptionHandler {
  String get statusCodeKey;
  String get statusMessageKey;
  String get successCode;
  String get errorCode;
  void handleErrorResponse(Map? data);
}
```

---

### MiExceptionHandler (Concrete)

**Location:** `lib/src/core/exception/MiExceptionHandler.dart`

Standard keys for mEye API backend.

```dart
class MiExceptionHandler implements IMiExceptionHandler {
  @override
  String get statusCodeKey => 'STATUS_CODE';
  @override
  String get statusMessageKey => 'STATUS_MESSAGE';
  @override
  String get successCode => 'MIS-200';
  @override
  String get errorCode => '';
  
  @override
  void handleErrorResponse(Map? data) { }  // no-op
}
```

Used by `APIRepository` to validate responses.

---

## Summary

- **Repositories:** Abstraction for data access (config, user, API, storage, errors)
- **State models:** Immutable snapshots and configuration bundles
- **Exception hierarchy:** Rooted in `MiException`; caught by `MiCubit.handleError()`
- **Enums:** `PageState` tracks lifecycle; components registered in `MiFactory`

← Back to [Implementation reference](README.md)
