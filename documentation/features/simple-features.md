# Simple Features

Five single-purpose features covering authentication, UI layout, notifications, popups, and theming. Each is self-contained and composed of model/action/repository/UI components.

## Authentication

Handle user sign-in via Google, persist credentials, and maintain auth status stream.

### AuthStatus

Enum for authentication states.

**Location:** `lib/src/features/auth/model/AuthStatus.dart`

- States: `unauthenticated`, `authenticated`, `unauthenticated`, `error`, `debugMode`
- Used to track sign-in lifecycle and guard route access

### SignInAction

Action dispatched to complete sign-in after token retrieval.

**Location:** `lib/src/features/auth/actions/SignInAction.dart`

**actionType key:** `"signIn"`

- `token` — ID token (resolved from action config)
- `userId` — user ID to store
- Calls `authRepository.completeSignIn()` to persist credentials and emit `authenticated` status

### SignoutAction

Action dispatched to sign out user.

**Location:** `lib/src/features/auth/actions/SignoutAction.dart`

**actionType key:** `"signout"`

- No params; calls `authRepository.signOut()`
- Triggers auth state to `unauthenticated`

### IAuthRepository

Abstract repository defining auth contract.

**Location:** `lib/src/features/auth/repositories/IAuthRepository.dart`

- Stream<AuthStatus> `status` — emits auth state changes
- `init()` — check sign-in status on app start
- `signIn()`, `signOut()` — abstract methods for subclasses
- `completeSignIn()` — store userId/token in secure storage, emit `authenticated`
- `completeSignOut()` — emit `unauthenticated`

### GAuthRepository

Google Sign-In implementation using `google_sign_in` package.

**Location:** `lib/src/features/auth/repositories/GAuthRepository.dart`

- Wraps GoogleSignIn singleton with lazy initialization via `_ensureInitialized()`
- `signIn()` — prompts user, extracts ID token, parses name/email
- `getIdToken()` — non-interactive lightweight auth check; throws if no token
- **Gotcha:** requires Firebase/Google Cloud config; serverClientId needed for some platforms

### MiAuthWrapper

Stateful widget wrapping protected routes; redirects if auth fails.

**Location:** `lib/src/features/auth/ui/MiAuthWrapper.dart`

- Takes `authRedirect` callback: `(context, appState, routerState) -> redirectUrl?`
- Runs redirect check on mount; navigates if callback returns non-null route
- Displays loading/error widgets during auth check if provided

### LoginPage

Placeholder UI for sign-in (currently empty).

**Location:** `lib/src/features/auth/ui/LoginPage.dart`

- Reserved for login form/button UI
- Integrates with GAuthRepository to trigger `signIn()`

---

## GL (Generic Layout)

Render generic UI from JSON config; enables serverless page customization.

### GLCubit

Cubit handling GL page state and generic error recovery.

**Location:** `lib/src/features/gl/cubit/GLCubit.dart`

- Extends MiCubit; manages GLState
- `invokeCustomAction()` — hook for GL-specific actions (currently no-op)
- `handleError()` — catches MiException; emits silent error message (2s timeout)
- Emits `PageState.silentError` with message on exception

### GLState

Immutable state for GL pages.

**Location:** `lib/src/features/gl/cubit/GLState.dart`

- Fields: `data`, `uiConfig`, `pageArgs`, `ui`, `pageState`, `stateMessage`, `updates`
- `init()` — starts in loading state with "working" message
- `copyWith()` — returns new state with overrides

### MyRouter

Static router factory; branches on platform (web vs. mobile).

**Location:** `lib/src/features/gl/router/router.dart`

- `router` — getter returns GoRouter (web or app)
- `webRouter` — single route `/:URL` → GLPage (dynamic URL routing)
- `appRouter` — multi-route mobile app (partially implemented)

### GLPage

Stateful wrapper mounting GLCubit and passing config to MiPage.

**Location:** `lib/src/features/gl/GLPage.dart`

- Takes `uiConfig` (JSON string) and `pageArgs` (route params)
- Merges `uiConfig` into pageArgs as `json` key
- Renders `MiPage<GLCubit>` (core UI builder)

### DefaultPage

Route resolver for pattern-based URL routing; fallback home page.

**Location:** `lib/src/features/gl/DefaultPage.dart`

- `resolveRoute(routes, url)` — match URL to pattern (supports `:param` syntax)
- Extracts path parameters, returns route config
- Currently used on app startup; mirrors web's dynamic routing

---

## Notifications

Handle Firebase Cloud Messaging and local notifications.

### MiNotification (MiNotificationOld)

Data model for push notifications.

**Location:** `lib/src/features/notification/MiNotification.dart`

- Fields: `messageId`, `title`, `body`, `data` (payload)
- `fromRemoteMessage()` — factory converts FCM RemoteMessage to MiNotification
- `getDataFromRemoteMessage()` — static helper parsing nested JSON in FCM data
- Decodes nested `data` and `metaData` fields (commonly JSON-encoded)

### OldNotificationRepository

**Location:** `lib/src/features/notification/OldNotificationRepository.dart`

- **Status:** Deprecated/legacy (entire file commented out)
- Old implementation referenced for reference only; do not use

### NotificationRepository

Single-purpose notifications setup and streaming.

**Location:** `lib/src/features/notification/repositories/NotificationRepository.dart`

- Stream<MiNotification> `stream` — emits all incoming notifications
- `init()` — request Android notification permissions if needed
- `initPlugin()` — initialize FlutterLocalNotifications with callbacks
- `androidNotificationChannels` — map of notification channels (default: empty/base set)

**Extension contract (host apps subclass this):** the following are no-op/empty-body by default and
are meant to be overridden — `androidNotificationChannels` (add app-specific channels, e.g. a
high-priority order-alert channel), `handleNotificationTap(notification)`, `handleNotificationAction(...)`
(user tapped a notification action button), `handleForegroundMessage(message)` (customize in-foreground
display), `sendCustomNotification(notification)` (override the actual send mechanism, e.g. add
full-screen intents or a ringtone for critical alerts). `sendNotification()` and `clear()` are also
overridable. See `lib/src/features/notification/repositories/NotificationRepository.dart` for exact
signatures.
- Handles both foreground and background notification responses

---

## Popups

Modal popup system; dispatch and dismiss via actions.

### MiPopup

Dialog/overlay widget rendering popup config.

**Location:** `lib/src/features/popup/ui/MiPopup.dart`

- Config-driven: builds from `config` map (title, body, buttons, etc.)
- `cancelButtonAction` — auto-sets to hidePopup if missing and `required != true`
- Tap outside dismisses (routes cancel action)
- Inherits from MiStatelessWidgetDeprecated; uses cubit for action dispatch

### ShowPopup

Action to display popup on screen.

**Location:** `lib/src/features/popup/actions/ShowPopup.dart`

**actionType key:** `"showPopup"`

- `popup` — config map (title, body, buttons, etc.)
- Calls `popupRepository.setPopup(popup, widgetArgs)`

### HidePopup

Action to dismiss active popup.

**Location:** `lib/src/features/popup/actions/HidePopup.dart`

**actionType key:** `"hidePopup"`

- No params; calls `popupRepository.removePopup()`
- Broadcasts null to stream (listeners hide widget)

### PopupRepository

Stateless repository managing popup state via broadcast stream.

**Location:** `lib/src/features/popup/repositories/PopupRepository.dart`

- Stream<Map?> `popupStream` — emits config or null
- `setPopup()` — broadcast new config
- `removePopup()` — broadcast null (dismisses popup)
- `popup` getter — current popup or null

---

## Theme

Centralized theme configuration, state, and repository. Covers both `lib/src/features/theme/` (Cubit & repository) and `lib/src/theme/` (models & helpers).

### ThemeCubit

BLoC managing theme state from repository.

**Location:** `lib/src/features/theme/ThemeCubit.dart`

- Listens to `ThemeRepository.stream`; emits ThemeState on updates
- `updateTheme(Map?)` — callback when repository theme changes
- Disposes stream subscription on close

### ThemeState

Immutable state holding theme data and mode.

**Location:** `lib/src/features/theme/ThemeState.dart`

- `themeData` — full theme config map (colors, components, etc.)
- `themeMode` — enum: Light or Dark
- `copyWith()` — returns new state with overrides

### ITheme

Default theme data provider.

**Location:** `lib/src/features/theme/ITheme.dart`

- `themeData` getter — returns large map of colors (Material 3 palette) and textField config
- Colors named: corePrimary, primary, secondary, error, surface, etc.
- Extends across Material 3 spec (primary, secondary, tertiary, containers, etc.)

### ThemeRepository

Single theme manager; streams updates and provides color lookup.

**Location:** `lib/src/features/theme/ThemeRepository.dart`

- Stream<Map?> `stream` — emits theme data on `setTheme()`
- `setTheme(Map?)` — update current theme, recreate ColorHelper
- `get(String? color)` — resolve hex color string to Color object
- `getComponentTheme()` — fetch theme for specific component (textfield, button, etc.)
- Holds ColorHelper for color parsing

### CustomTheme (theme.dart)

Static theme utility for color lookups.

**Location:** `lib/src/theme/theme.dart`

- Static getters: `bgColor`, `accent`, `green`, `red`, `t1-t5` (text shades), `disabled`, `black`, `white`, etc.
- `get(String color)` — parse hex `#RRGGBB` or switch on named color
- Fallback for colors: returns `#000000` if not found
- Used in widgets for quick Color access

### ThemeModel

Placeholder (empty stub).

**Location:** `lib/src/theme/ThemeModel.dart`

- Currently unused; reserved for theme data serialization/deserialization
