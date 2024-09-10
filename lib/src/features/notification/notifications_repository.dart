import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:misrut_core/misrut_core.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage? message) async {}

class NotificationRepository {
  final APIRepository _apiRepository;
  final StorageRepository _storageRepository;
  final IUserRepository _userRepository;
  final bool _isMerchantApp;
  NotificationRepository({
    required StorageRepository storageRepository,
    required APIRepository apiRepository,
    required IUserRepository userRepository,
    required bool isMerchantApp,
  })  : _storageRepository = storageRepository,
        _apiRepository = apiRepository,
        _userRepository = userRepository,
        _isMerchantApp = isMerchantApp,
        super();

  final _streamController = StreamController<MiNotification>.broadcast();

  final _flutterLocalNotification = FlutterLocalNotificationsPlugin();

  final _androidNotificationChannel = const AndroidNotificationChannel(
    "app_notifications",
    "App Notifications",
    description:
        "This is a channel which will be used for all the important app notifications",
    importance: Importance.max,
  );

  Stream<MiNotification> get stream => _streamController.stream;

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;
  }

  void addToStream(RemoteMessage? message) {
    if (message != null) {
      _streamController.sink.add(
        MiNotification(
          messageId: message.messageId,
          title: message.notification?.title,
          message: message.notification?.body,
          data: message.data,
        ),
      );
    }
    handleMessage(message);
  }

  Future<void> initNotifications() async {
    await initLocalNotifications();
    await initPushNotification();
  }

  Future<void> initLocalNotifications() async {
    const iOS = DarwinInitializationSettings();
    const android = AndroidInitializationSettings('misrut_noti_logo');
    const settings = InitializationSettings(android: android, iOS: iOS);
    await _flutterLocalNotification.initialize(
      settings,
      onDidReceiveNotificationResponse: (payload) {
        final message = RemoteMessage.fromMap(
          jsonDecode(payload.toString()),
        );
        handleMessage(message);
      },
    );

    final platform =
        _flutterLocalNotification.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await platform?.createNotificationChannel(_androidNotificationChannel);
  }

  Future<void> initPushNotification() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,
    );
    await FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {});
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
      addToStream(message);
    });

    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) {
        final notification = message.notification;
        if (notification == null) {
          return;
        }
        _flutterLocalNotification.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _androidNotificationChannel.id,
              _androidNotificationChannel.name,
              channelDescription: _androidNotificationChannel.description,
              icon: "misrut_noti_logo",
              priority: Priority.max,
              importance: Importance.max,
            ),
          ),
          payload: jsonEncode(
            message.toMap(),
          ),
        );
        addToStream(message);
      },
    );
  }

  Future<void> sendNotificationToken() async {
    String? notifToken = await _storageRepository.get(key: 'NOTIF_TOKEN');
    final firebaseMessaging = FirebaseMessaging.instance;
    String? newNotifToken = await firebaseMessaging.getToken();
    Map<String, dynamic> resp;
    if (notifToken != newNotifToken && newNotifToken != null) {
      String? deviceId = await getDeviceId();
      if (!_isMerchantApp) {
        resp = await createCustomerNotifTokenApi(
          deviceId: deviceId ?? "",
          notifToken: newNotifToken,
        );
      } else {
        resp = await createMerchantNotifTokenApi(
          deviceId: deviceId ?? "",
          notifToken: newNotifToken,
        );
      }
      if (resp.isNotEmpty) {
        await _storageRepository.write(
          key: 'NOTIF_TOKEN',
          value: newNotifToken,
        );
      }
    }
  }

  Future<Map<String, dynamic>> createCustomerNotifTokenApi({
    required String deviceId,
    required String notifToken,
  }) async {
    Map<String, dynamic> resp = await _apiRepository.post(
      path: "/gl",
      data: {
        Constants.workflow: "notification",
        Constants.action: "createNotifToken",
        "USER_ID": _userRepository.user?["USER_ID"],
        "DEVICE_ID": deviceId,
        "NOTIF_TOKEN": notifToken,
        "NOTIF_TYPE": 1
      },
    );
    return resp;
  }

  Future<Map<String, dynamic>> createMerchantNotifTokenApi({
    required String deviceId,
    required String notifToken,
  }) async {
    Map<String, dynamic> resp = await _apiRepository.post(
      path: "/gl",
      data: {
        Constants.workflow: "notification",
        Constants.action: "createMerchantNotifToken",
        "USER_ID": _userRepository.user?["USER_ID"],
        "MERCH_ID": _userRepository.user?["MERCH_ID"],
        "DEVICE_ID": deviceId,
        "NOTIF_TOKEN": notifToken,
        "NOTIF_TYPE": 1
      },
    );
    return resp;
  }

  Future<String?> getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.id; // unique ID on Android
    }
    return null;
  }

  void clear() {
    _storageRepository.delete(key: 'NOTIF_TOKEN');
  }
}
