// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'dart:isolate';
// import 'dart:ui';

// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
// import 'package:flutter_timezone/flutter_timezone.dart';
// import 'package:misrut_core/misrut_core.dart';
// import 'package:timezone/data/latest_all.dart' as tz;
// import 'package:timezone/timezone.dart' as tz;

// class OldNotificationRepository {
//   final APIRepository _apiRepository;
//   final StorageRepository _storageRepository;
//   final UserRepository _userRepository;
//   final bool _isMerchantApp;

//   OldNotificationRepository({
//     required StorageRepository storageRepository,
//     required APIRepository apiRepository,
//     required UserRepository userRepository,
//     required bool isMerchantApp,
//   })  : _storageRepository = storageRepository,
//         _apiRepository = apiRepository,
//         _userRepository = userRepository,
//         _isMerchantApp = isMerchantApp,
//         super();

//   final _streamController = StreamController<MiNotification>.broadcast();

//   final _flutterLocalNotification = FlutterLocalNotificationsPlugin();

//   static const _androidNotificationChannel = AndroidNotificationChannel(
//     "app_notifications",
//     "App Notifications",
//     description:
//         "This is a channel which will be used for all the important app notifications",
//     importance: Importance.high,
//   );

//   static const _androidChannelOrderUpdates = AndroidNotificationChannel(
//     "order_updates",
//     "Order Updates",
//     description: "All order status related notifications",
//     importance: Importance.max,
//   );

//   Stream<MiNotification> get stream => _streamController.stream;

//   void handleMessage(RemoteMessage? message) {
//     if (message == null) return;
//   }

//   void addToStream(RemoteMessage? message) {
//     if (message != null) {
//       Map<String, dynamic> data = message.data;
//       if (message.notification?.title == "FST") {
//         data['fullScreenIntent'] = true;
//       }
//       _streamController.sink.add(
//         MiNotification(
//           messageId: message.messageId,
//           title: message.notification?.title,
//           message: message.notification?.body,
//           data: data,
//         ),
//       );
//     }
//     handleMessage(message);
//   }

//   Future<void> initNotifications() async {
//     await initLocalNotifications();
//     await initPushNotification();
//     await FlutterRingtonePlayer().stop();
//   }

//   Future<void> initLocalNotifications() async {
//     const iOS = DarwinInitializationSettings();
//     const android = AndroidInitializationSettings('misrut_noti_logo');
//     const settings = InitializationSettings(android: android, iOS: iOS);
//     await _flutterLocalNotification.initialize(
//       settings,
//       onDidReceiveNotificationResponse: (notificationResponse) {
//         switch (notificationResponse.notificationResponseType) {
//           case NotificationResponseType.selectedNotification:
//             final message = RemoteMessage.fromMap(
//               jsonDecode(notificationResponse.toString()),
//             );
//             handleMessage(message);
//             break;
//           case NotificationResponseType.selectedNotificationAction:
//             if (notificationResponse.actionId == 'dismiss_ringtone') {
//               IsolateNameServer.lookupPortByName("ringtoneTest")?.send("stop");
//             }
//             break;
//         }
//         final message = RemoteMessage.fromMap(
//           jsonDecode(notificationResponse.toString()),
//         );
//         handleMessage(message);
//       },
//       // onDidReceiveBackgroundNotificationResponse: (payload) {
//       //   final message = RemoteMessage.fromMap(
//       //     jsonDecode(payload.toString()),
//       //   );
//       //   handleMessage(message);
//       // },
//     );
//     tz.initializeTimeZones();
//     final String timeZoneName = await FlutterTimezone.getLocalTimezone();
//     tz.setLocalLocation(tz.getLocation(timeZoneName));
//     final platform =
//         _flutterLocalNotification.resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin>();
//     await platform?.createNotificationChannel(_androidNotificationChannel);
//   }

//   @pragma('vm:entry-point')
//   static Future<void> backgroundMessageHandler(RemoteMessage message) async {
//     if (message.notification == null) {
//       return;
//     }
//     print(message.notification?.title);
//     FlutterRingtonePlayer ringtonePlayer = FlutterRingtonePlayer();
//     ReceivePort receiver = ReceivePort();
//     IsolateNameServer.registerPortWithName(receiver.sendPort, "ringtoneTest");
//     receiver.listen((message) async {
//       if (message == "stop") {
//         await ringtonePlayer.stop();
//       }
//     });
//     FlutterLocalNotificationsPlugin().show(
//       message.notification.hashCode,
//       "FST Success",
//       message.notification!.body,
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           _androidNotificationChannel.id,
//           _androidNotificationChannel.name,
//           channelDescription: _androidNotificationChannel.description,
//           icon: "misrut_noti_logo",
//           priority: Priority.max,
//           importance: Importance.max,
//           fullScreenIntent: true,
//           actions: <AndroidNotificationAction>[
//             const AndroidNotificationAction(
//               'dismiss_ringtone',
//               'Dismiss',
//             ),
//           ],
//         ),
//       ),
//       payload: jsonEncode(
//         message.toMap(),
//       ),
//     );
//     ringtonePlayer.play(
//       android: AndroidSounds.ringtone,
//       ios: IosSounds.glass,
//       looping: true,
//       // Android only - API >= 28
//       volume: 1,
//       // Android only - API >= 28
//       asAlarm: true, // Android only - all APIs
//     );
//   }

//   Future<void> sendNotification(RemoteMessage message) async {
//     final notification = message.notification;
//     if (notification == null) {
//       return;
//     }
//     FlutterRingtonePlayer ringtonePlayer = FlutterRingtonePlayer();
//     ReceivePort receiver = ReceivePort();
//     IsolateNameServer.registerPortWithName(receiver.sendPort, "ringtoneTest");
//     receiver.listen((message) async {
//       if (message == "stop") {
//         await ringtonePlayer.stop();
//       }
//     });
//     ringtonePlayer.play(
//       android: AndroidSounds.ringtone,
//       ios: IosSounds.glass,
//       looping: true,
//       // Android only - API >= 28
//       volume: 1,
//       // Android only - API >= 28
//       asAlarm: true, // Android only - all APIs
//     );
//     print(message.notification?.title);
//     FlutterLocalNotificationsPlugin().show(
//       message.notification.hashCode,
//       "FST Success",
//       message.notification!.body,
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           _androidNotificationChannel.id,
//           _androidNotificationChannel.name,
//           channelDescription: _androidNotificationChannel.description,
//           icon: "misrut_noti_logo",
//           priority: Priority.max,
//           importance: Importance.max,
//           fullScreenIntent: true,
//           actions: <AndroidNotificationAction>[
//             const AndroidNotificationAction(
//               'dismiss_ringtone',
//               'Dismiss',
//             ),
//           ],
//         ),
//       ),
//       payload: jsonEncode(
//         message.toMap(),
//       ),
//     );
//     addToStream(message);
//   }

//   Future<void> initPushNotification() async {
//     await FirebaseMessaging.instance
//         .setForegroundNotificationPresentationOptions(
//       alert: true,
//       sound: true,
//       badge: true,
//     );
//     await FirebaseMessaging.instance
//         .getInitialMessage()
//         .then((RemoteMessage? message) {});
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
//       addToStream(message);
//     });

//     FirebaseMessaging.onMessage.listen(
//       (RemoteMessage message) async {
//         sendNotification(message);
//       },
//     );
//   }

//   Future<void> sendNotificationToken() async {
//     String? notifToken = await _storageRepository.get(key: 'NOTIF_TOKEN');
//     final firebaseMessaging = FirebaseMessaging.instance;
//     String? newNotifToken = await firebaseMessaging.getToken();
//     Map<String, dynamic> resp;
//     if (notifToken != newNotifToken && newNotifToken != null) {
//       String? deviceId = await getDeviceId();
//       if (!_isMerchantApp) {
//         resp = await createCustomerNotifTokenApi(
//           deviceId: deviceId ?? "",
//           notifToken: newNotifToken,
//         );
//       } else {
//         resp = await createMerchantNotifTokenApi(
//           deviceId: deviceId ?? "",
//           notifToken: newNotifToken,
//         );
//       }
//       if (resp.isNotEmpty) {
//         await _storageRepository.write(
//           key: 'NOTIF_TOKEN',
//           value: newNotifToken,
//         );
//       }
//     }
//   }

//   Future<Map<String, dynamic>> createCustomerNotifTokenApi({
//     required String deviceId,
//     required String notifToken,
//   }) async {
//     Map<String, dynamic> resp = await _apiRepository.post(
//       path: "/gl",
//       data: {
//         Constants.workflow: "notification",
//         Constants.action: "createNotifToken",
//         "USER_ID": _userRepository.user?["USER_ID"],
//         "DEVICE_ID": deviceId,
//         "NOTIF_TOKEN": notifToken,
//         "NOTIF_TYPE": 1
//       },
//     );
//     return resp;
//   }

//   Future<Map<String, dynamic>> createMerchantNotifTokenApi({
//     required String deviceId,
//     required String notifToken,
//   }) async {
//     Map<String, dynamic> resp = await _apiRepository.post(
//       path: "/gl",
//       data: {
//         Constants.workflow: "notification",
//         Constants.action: "createMerchantNotifToken",
//         "USER_ID": _userRepository.user?["USER_ID"],
//         "MERCH_ID": _userRepository.user?["MERCH_ID"],
//         "DEVICE_ID": deviceId,
//         "NOTIF_TOKEN": notifToken,
//         "NOTIF_TYPE": 1
//       },
//     );
//     return resp;
//   }

//   Future<String?> getDeviceId() async {
//     var deviceInfo = DeviceInfoPlugin();
//     if (Platform.isIOS) {
//       var iosDeviceInfo = await deviceInfo.iosInfo;
//       return iosDeviceInfo.identifierForVendor; // unique ID on iOS
//     } else if (Platform.isAndroid) {
//       var androidDeviceInfo = await deviceInfo.androidInfo;
//       return androidDeviceInfo.id; // unique ID on Android
//     }
//     return null;
//   }

//   void clear() {
//     _storageRepository.delete(key: 'NOTIF_TOKEN');
//   }
// }
