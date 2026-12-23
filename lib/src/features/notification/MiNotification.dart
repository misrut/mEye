import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MiNotificationOld extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map? data;

  const MiNotificationOld({
    this.messageId = '',
    this.title = '',
    this.body = '',
    this.data = const {},
    String? message,
  });

  MiNotificationOld copyWith({
    String? messageId,
    String? title,
    String? body,
    Map? payload,
  }) {
    return MiNotificationOld(
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      data: payload ?? data,
    );
  }

  factory MiNotificationOld.fromRemoteMessage(
    RemoteMessage remoteMessage,
  ) {
    Map data = remoteMessage.data;
    if (data['data'] is String) {
      data['data'] = jsonDecode(data['data'] ?? "{}");
    }
    if (data['metaData'] is String) {
      data['metaData'] = jsonDecode(data['metaData'] ?? "{}");
    }
    return MiNotificationOld(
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

  factory MiNotificationOld.fromNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    final message = RemoteMessage.fromMap(
      jsonDecode(notificationResponse.payload ?? "{}"),
    );
    return MiNotificationOld.fromRemoteMessage(message);
  }

  @override
  List<Object?> get props => [messageId, title, body, data];
}

class MiNotification extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map? data;
  final Map? metaData;
  final Map? remoteMessageMap;

  const MiNotification({
    this.messageId = '',
    this.title = '',
    this.body = '',
    this.data = const {},
    this.metaData = const {},
    this.remoteMessageMap = const {},
  });

  MiNotification copyWith({
    String? messageId,
    String? title,
    String? body,
    Map? data,
    Map? metaData,
    Map? remoteMessageMap,
  }) {
    return MiNotification(
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      metaData: metaData ?? this.metaData,
      remoteMessageMap: remoteMessageMap ?? this.remoteMessageMap,
    );
  }

  factory MiNotification.fromMap(Map? map) {
    return MiNotification(
      messageId: map?['messageId'],
      title: map?['title'],
      body: map?['body'],
      data: map?['data'],
      metaData: map?['metaData'],
      remoteMessageMap: map?['remoteMessageMap'],
    );
  }

  Map toMap() {
    return {
      "messageId": messageId,
      "title": title,
      "body": body,
      "data": data,
      "metaData": metaData,
      "remoteMessageMap": remoteMessageMap,
    };
  }

  factory MiNotification.fromRemoteMessage(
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
    return MiNotification(
      messageId: remoteMessage.messageId,
      title: remoteMessage.notification?.title,
      body: remoteMessage.notification?.body,
      data: data,
      metaData: metaData,
      remoteMessageMap: remoteMessage.toMap(),
    );
  }

  RemoteMessage get remoteMessage {
    return RemoteMessage.fromMap(
        (remoteMessageMap ?? {}).cast<String, dynamic>());
  }

  factory MiNotification.fromNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    if (notificationResponse.payload == null) return const MiNotification();
    return MiNotification.fromMap(jsonDecode(notificationResponse.payload!));
  }

  @override
  List<Object?> get props =>
      [messageId, title, body, data, metaData, remoteMessageMap];
}
