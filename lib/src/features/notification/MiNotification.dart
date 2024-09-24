import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MiNotification extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map? data;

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
    Map? payload,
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
    Map data = remoteMessage.data;
    if (data['data'] is String) {
      data['data'] = jsonDecode(data['data'] ?? "{}");
    }
    if (data['metaData'] is String) {
      data['metaData'] = jsonDecode(data['metaData'] ?? "{}");
    }
    return MiNotification(
      messageId: remoteMessage.messageId,
      title: remoteMessage.notification?.title,
      message: remoteMessage.notification?.body,
      data: data,
    );
  }

  static Map getDataFromRemoteMessage(RemoteMessage remoteMessage) {
    Map data = remoteMessage.data;
    if (data['data'] is String) {
      data['data'] = jsonDecode(data['data'] ?? "{}");
    }
    if (data['metaData'] is String) {
      data['metaData'] = jsonDecode(data['metaData'] ?? "{}");
    }
    return data;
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

class MiNotificationNew extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map? data;
  final Map? metaData;

  const MiNotificationNew({
    this.messageId = '',
    this.title = '',
    this.body = '',
    this.data = const {},
    this.metaData = const {},
    String? message,
  });

  MiNotificationNew copyWith({
    String? messageId,
    String? title,
    String? body,
    Map? data,
    Map? metaData,
  }) {
    return MiNotificationNew(
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      metaData: metaData ?? this.metaData,
    );
  }

  factory MiNotificationNew.fromMap(Map? map) {
    return MiNotificationNew(
      messageId: map?['messageId'],
      title: map?['title'],
      body: map?['body'],
      data: map?['data'],
      metaData: map?['metaData'],
    );
  }

  Map toMap() {
    return {
      "messageId": messageId,
      "title": title,
      "body": body,
      "data": data,
      "metaData": metaData,
    };
  }

  factory MiNotificationNew.fromRemoteMessage(
    RemoteMessage remoteMessage,
  ) {
    Map data = {};
    if (remoteMessage.data['data'] is String) {
      data = jsonDecode(remoteMessage.data['data']!);
    } else if (remoteMessage.data['data'] is Map) {
      data = remoteMessage.data['data'];
    }
    Map metaData = {};
    if (remoteMessage.data['metaData'] is String) {
      metaData = jsonDecode(remoteMessage.data['metaData']!);
    } else if (remoteMessage.data['metaData'] is Map) {
      metaData = remoteMessage.data['metaData'];
    }
    return MiNotificationNew(
      messageId: remoteMessage.messageId,
      title: remoteMessage.notification?.title,
      message: remoteMessage.notification?.body,
      data: data,
      metaData: metaData,
    );
  }

  factory MiNotificationNew.fromNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    return MiNotificationNew.fromMap(
        jsonDecode(notificationResponse.payload ?? "{}"));
  }

  @override
  List<Object?> get props => [messageId, title, body, data, metaData];
}
