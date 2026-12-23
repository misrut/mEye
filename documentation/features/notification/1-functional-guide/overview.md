# Notifications Overview

## What It Does

NotificationRepository wraps Firebase Cloud Messaging and local notifications, emitting MiNotification objects to a stream. Handles foreground display, background tap, and action button responses. Parses nested JSON in FCM data/metaData fields. Supports Android notification channels with configurable priority.

## Why It's Isolated

Notifications are infrastructure, not UI. The repository stream lets any page listen without coupling to notification logic. Host apps override extension points (handleNotificationTap, sendCustomNotification, androidNotificationChannels) to inject app-specific behavior (e.g., full-screen intents, ringtones, routing).

## Real Usage

Host app calls `notificationRepository.initPlugin()` in main.dart, then subclasses NotificationRepository to override `androidNotificationChannels` (add order-alert channel) and `handleNotificationTap` (navigate to order detail). On FCM message, repository calls `sendNotification()`, which calls `sendCustomNotification()` first (host override chance), then falls back to local plugin display.
