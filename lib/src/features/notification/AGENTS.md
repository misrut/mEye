# Notifications — rules

Load when: editing notifications.

Handles Firebase Cloud Messaging and local notifications via NotificationRepository, emitting a stream of MiNotification models. Two-level architecture: platform-specific setup (Android channels, callbacks) + app-level streaming.

## Conventions

- **Data model:** MiNotification (fields: messageId, title, body, data payload); factory `fromRemoteMessage()` converts FCM RemoteMessage; static helper `getDataFromRemoteMessage()` parses nested JSON in data/metaData fields.
- **Repository pattern:** NotificationRepository manages StreamController<MiNotification>, exposes as `stream`; `init()` requests Android permissions; `initPlugin()` sets up FlutterLocalNotifications with foreground/background callbacks.
- **Android channels:** Static map `androidNotificationChannels` defines channel config (high importance for app notifications).
- **Legacy code:** OldNotificationRepository is commented out; DO NOT use. New work always uses NotificationRepository.
- **Callback handling:** Plugin handles both foreground and background notification responses; routes via GoRouter.

## Reference docs

See documentation/features/simple-features.md § Notifications for MiNotification fields, plugin setup details, and FCM data format expectations.
