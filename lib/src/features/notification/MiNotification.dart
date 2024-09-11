import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MiNotification extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map<String, dynamic>? data;

  const MiNotification({
    this.messageId = '',
    this.title = '',
    this.body = '',
    this.data = const {},
    String? message,
  });

  MiNotification copyWith({
    String? messageId,
    String? title,
    String? body,
    Map<String, dynamic>? payload,
  }) {
    return MiNotification(
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      data: payload ?? data,
    );
  }

  factory MiNotification.fromRemoteMessage(
    RemoteMessage remoteMessage,
  ) {
    return MiNotification(
      messageId: remoteMessage.messageId,
      title: remoteMessage.notification?.title,
      message: remoteMessage.notification?.body,
      data: remoteMessage.data,
    );
  }

  factory MiNotification.fromNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    final message = RemoteMessage.fromMap(
      jsonDecode(notificationResponse.payload ?? "{}"),
    );
    return MiNotification.fromRemoteMessage(message);
  }

  @override
  List<Object?> get props => [messageId, title, body, data];
}
