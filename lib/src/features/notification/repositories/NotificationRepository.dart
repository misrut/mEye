import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/meye.dart';

class NotificationRepository {
  NotificationRepository();

  final controller = StreamController<MiNotification>.broadcast();

  Stream<MiNotification> get stream => controller.stream;

  static final notificationPlugin = FlutterLocalNotificationsPlugin();

  static const String appNotificationsChannelId = "app_notifications";

  Map<String, AndroidNotificationChannel> get androidNotificationChannels => {
        appNotificationsChannelId: const AndroidNotificationChannel(
          appNotificationsChannelId,
          "App Notifications",
          description:
              "This is a channel which will be used for all the important app notifications",
          importance: Importance.high,
        ),
      };

  void addToStream(MiNotification? notification) {
    if (notification != null) {
      controller.sink.add(notification);
    }
  }

  String get logoName => 'default_icon';

  FutureOr<void> init() async {
    final platform = notificationPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if ((await platform?.areNotificationsEnabled()) == false) {
      platform?.requestNotificationsPermission();
    }
  }

  // Call in main.dart
  Future<void> initPlugin(
      {void Function(NotificationResponse)?
          userInteractionBackgroundCallback}) async {
    const iOS = DarwinInitializationSettings();
    var android = AndroidInitializationSettings(logoName);
    var settings = InitializationSettings(android: android, iOS: iOS);
    await notificationPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: userInteractionCallback,
      onDidReceiveBackgroundNotificationResponse:
          userInteractionBackgroundCallback ??
              NotificationRepository.userInteractionBackgroundCallback,
    );
    final androidImplementation = notificationPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final List<AndroidNotificationChannel>? existingChannels =
          await androidImplementation.getNotificationChannels();
      for (final channel in androidNotificationChannels.values) {
        final bool missing = existingChannels == null ||
            !existingChannels.contains(channel);
        if (missing) {
          await androidImplementation.createNotificationChannel(channel);
        }
      }
    }
    // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,
    );
    await FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        addToStream(MiNotification.fromRemoteMessage(message));
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
      addToStream(MiNotification.fromRemoteMessage(message!));
    });
    FirebaseMessaging.onMessage.listen(handleForegroundMessage);
  }

  void userInteractionCallback(
      NotificationResponse notificationResponse) async {
    switch (notificationResponse.notificationResponseType) {
      case NotificationResponseType.selectedNotification:
        MiNotification notification =
            MiNotification.fromNotificationResponse(notificationResponse);
        await handleNotificationTap(notification);
        addToStream(notification);
        break;
      case NotificationResponseType.selectedNotificationAction:
        await handleNotificationAction(notificationResponse);
        addToStream(
            MiNotification.fromNotificationResponse(notificationResponse));
        break;
    }
  }

  FutureOr<void> handleNotificationTap(MiNotification notification) {}

  FutureOr<void> handleNotificationAction(
      NotificationResponse notificationResponse) {}

  @pragma('vm:entry-point')
  static void userInteractionBackgroundCallback(
      NotificationResponse notificationResponse) {
    NotificationRepository notificationRepository = NotificationRepository();
    switch (notificationResponse.notificationResponseType) {
      case NotificationResponseType.selectedNotification:
        break;
      case NotificationResponseType.selectedNotificationAction:
        notificationRepository.handleNotificationAction(notificationResponse);
        break;
    }
  }

  Future<void> handleForegroundMessage(RemoteMessage message) async {
    sendNotification(MiNotification.fromRemoteMessage(message));
  }

  static Future<void> firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {}

  void handleMessageUI(BuildContext context, MiNotification? notification) {
    if (notification == null) return;
    if (notification.metaData?['ROUTE'] != null) {
      GoRouter.of(context).push('${notification.metaData!['ROUTE']}');
    }
  }

  Future<bool> sendCustomNotification(MiNotification notification) async {
    return false;
  }

  Future<void> sendNotification(MiNotification notification) async {
    if (await sendCustomNotification(notification)) {
      return;
    }
    AndroidNotificationChannel? androidNotificationChannel =
        androidNotificationChannels[appNotificationsChannelId];
    if (androidNotificationChannel == null) {
      return;
    }
    Priority? priority;
    if (notification.metaData?['PRIORITY'] is int) {
      priority = Priority.values
          .firstWhere((e) => e.value == notification.metaData!['PRIORITY']);
    }
    notificationPlugin.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          androidNotificationChannel.id,
          androidNotificationChannel.name,
          channelDescription: androidNotificationChannel.description,
          icon: logoName,
          priority: priority ?? Priority.max,
          importance: androidNotificationChannel.importance,
        ),
      ),
      payload: jsonEncode(
        notification.toMap(),
      ),
    );
    addToStream(notification);
  }

  void clear() {}
}
