# Notifications Architecture

## MiNotification Model

**Location:** `lib/src/features/notification/MiNotification.dart`

Data model for notifications:
- `messageId`, `title`, `body` — FCM fields
- `data` — parsed FCM data payload (auto-decodes JSON strings)
- `metaData` — parsed FCM metaData field (auto-decodes JSON strings)
- `remoteMessageMap` — full FCM RemoteMessage.toMap() for serialization
- Factories:
  - `fromRemoteMessage(RemoteMessage)` — parse FCM message; auto-decodes nested JSON in data/metaData
  - `fromNotificationResponse(NotificationResponse)` — parse local plugin response (background tap)
  - `fromMap(Map)` — deserialize from JSON
- `toMap()` — serialize to JSON (for payload storage)

**Note:** older `MiNotificationOld` class exists for reference; do not use

## NotificationRepository

**Location:** `lib/src/features/notification/repositories/NotificationRepository.dart`

- `stream` (getter) — Stream<MiNotification> broadcast; emits all notifications
- `init()` — request Android notification permissions
- `initPlugin({userInteractionBackgroundCallback})` — initialize FlutterLocalNotifications + FCM
  - Registers notification channels (default: appNotificationsChannelId = "app_notifications", importance.high)
  - Sets up FCM foreground options (alert, sound, badge)
  - Listens to `getInitialMessage()` (app launched from notification tap)
  - Listens to `onMessageOpenedApp` (app brought to foreground from notification)
  - Listens to `onMessage` (foreground messages) → calls `handleForegroundMessage()`

## Extension Points (Override in Host Subclass)

- `androidNotificationChannels` (getter) — map<String, AndroidNotificationChannel>; add custom channels (e.g., high-priority order alerts). Default: single "app_notifications" channel
- `handleNotificationTap(MiNotification)` — fired when user taps foreground/background notification
- `handleNotificationAction(NotificationResponse)` — fired when user taps action button on notification
- `handleForegroundMessage(RemoteMessage)` — customize in-foreground display (default: call sendNotification)
- `sendCustomNotification(MiNotification)` — override to handle notification display (e.g., full-screen intent, ringtone); return true if handled, false to use default local plugin
- `sendNotification(MiNotification)` — display notification via local plugin; calls sendCustomNotification first

## Static Callback (Background)

- `userInteractionBackgroundCallback(NotificationResponse)` — static pragma-marked callback for background notification taps (Dart Isolate context); calls `handleNotificationAction()` by default

## OldNotificationRepository (Deprecated)

**Location:** `lib/src/features/notification/OldNotificationRepository.dart`

**Status:** LEGACY — entire file commented out. Contains old implementation with timezone scheduling, ringtone player, and device-info detection. Do not use; reference only for migration.

---

## Gotchas

- FCM data/metaData fields that are JSON strings are auto-decoded; if both string and map exist, map wins
- Notification ID is `notification.hashCode`; taps use LocalNotifications plugin ID collision detection
- `sendCustomNotification()` returning false falls back to standard local plugin display; return true to suppress default behavior
