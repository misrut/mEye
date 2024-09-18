import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/misrut_core.dart';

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
      settings,
      onDidReceiveNotificationResponse: userInteractionCallback,
      onDidReceiveBackgroundNotificationResponse:
          userInteractionBackgroundCallback ??
              NotificationRepository.userInteractionBackgroundCallback,
    );
    final platform = notificationPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    List<AndroidNotificationChannel>? existingChannels =
        await platform?.getNotificationChannels();
    for (final channel in androidNotificationChannels.values) {
      if (!existingChannels!.contains(channel)) {
        await platform?.createNotificationChannel(channel);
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
    sendNotification(message);
  }

  static Future<void> firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
  }

  void handleMessageUI(BuildContext context, RemoteMessage? message) {
    if (message == null) return;
    if (message.data['route'] != null) {
      GoRouter.of(context).push('${message.data['route']}');
    }
  }

  Future<bool> sendCustomNotification(RemoteMessage message) async {
    return false;
  }

  Future<void> sendNotification(RemoteMessage message) async {
    if (message.notification == null) {
      return;
    }
    if (await sendCustomNotification(message)) {
      return;
    }
    AndroidNotificationChannel? androidNotificationChannel =
        androidNotificationChannels[appNotificationsChannelId];
    if (androidNotificationChannel == null) {
      return;
    }
    Priority? priority;
    if (MiNotification.getDataFromRemoteMessage(message)['PRIORITY'] is int) {
      priority = Priority.values.firstWhere((e) =>
          e.value ==
          MiNotification.getDataFromRemoteMessage(message)['PRIORITY']);
    }
    notificationPlugin.show(
      message.notification.hashCode,
      message.notification!.title,
      message.notification!.body,
      NotificationDetails(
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
        message.toMap(),
      ),
    );
    addToStream(MiNotification.fromRemoteMessage(message));
  }

  void clear() {}
}
