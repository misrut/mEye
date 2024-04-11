// import 'dart:async';
// import 'package:equatable/equatable.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:misrut_core/misrut_core.dart';

// part 'DeliveryState.dart';

// class DeliveryBloc extends Cubit<DeliveryState> {
//   final APIRepository _apiRepository;
//   final UserRepository _userRepository;
//   final AppRepository _appRepository;
//   final IAuthRepository _authRepository;
//   final bool _isMerchantApp;

//   late StreamSubscription<AuthStatus?> _authStatusSubscription;
//   late StreamSubscription<AppStatus?> _appStatusSubscription;

//   DeliveryBloc({
//     required APIRepository apiRepository,
//     required UserRepository userRepository,
//     required IAuthRepository authRepository,
//     required AppRepository appRepository,
//     required bool isMerchantApp,
//   })  : _userRepository = userRepository,
//         _apiRepository = apiRepository,
//         _authRepository = authRepository,
//         _isMerchantApp = isMerchantApp,
//         _appRepository = appRepository,
//         super(const DeliveryState()) {
//     // Temp: listen to AppStatus stream once implemented
//     _appStatusSubscription = _appRepository.statusStream.listen(
//       (event) {
//         if (event == AppStatus.working) {
//           appStarted();
//         }
//       },
//     );
//   }

//   @override
//   Future<void> close() {
//     _authStatusSubscription.cancel();
//     return super.close();
//   }

//   Future<void> updateOrderCount() async {
//     try {
//       Map<String, dynamic> ordersResponse = await _apiRepository.post(
//         path: "/gl",
//         data: {
//           "workflow": "order",
//           "action": "getOrderDetailsByDeliveryStatus",
//           "DELIVERY_BOY_ID": _userRepository.user!['USER_ID'],
//           "STATUS": [3],
//           "OFFSET": "1",
//           "LIMIT": "100",
//         },
//       );
//       if ((ordersResponse['DATA']?['ITEMS'] as List? ?? []).isNotEmpty) {
//         emit(state.copyWith(
//             orderCount:
//                 (ordersResponse['DATA']?['ITEMS'] as List? ?? []).length));
//       }
//       if (await Geolocator.isLocationServiceEnabled()) {
//         emit(state.copyWith(status: LocationStatus.serviceEnabled));
//       } else {
//         emit(state.copyWith(status: LocationStatus.serviceDisabled));
//       }
//     } catch (e) {
//       // if (e is CustomException && e.errorCode == 'MIS-403') {
//       //   authBloc.add(const SignOut());
//       // }
//     }
//   }

//   void emitLocation() async {
//     final service = FlutterBackgroundService();
//     if (state.orderCount != 0 &&
//         state.status == LocationStatus.serviceEnabled) {
//       service.startService();
//       bool serviceStarted = false;
//       while (!serviceStarted) {
//         serviceStarted = await service.isRunning();
//         if (serviceStarted) {
//           service.invoke('emitLocation', {
//             'USER_ID': _userRepository.user!['USER_ID'],
//             'TOKEN': _apiRepository.token,
//             // 'apiRepository': _apiRepository,
//           });
//         }
//         Future.delayed(const Duration(seconds: 1));
//       }
//     } else {
//       if (await service.isRunning()) {
//         service.invoke('stopService');
//       }
//     }
//   }

//   void initLocation() async {
//     try {
//       await updateOrderCount();
//       emitLocation();
//     } catch (_) {
//       emit(state.copyWith(status: LocationStatus.error));
//     }
//   }

//   void onPermissionSuccess() async {
//     if (_isMerchantApp) {
//       if (state.orderCount > 0) {
//         if (await Geolocator.isLocationServiceEnabled()) {
//           emit(state.copyWith(status: LocationStatus.serviceEnabled));
//           initLocation();
//         } else {
//           emit(state.copyWith(status: LocationStatus.serviceDisabled));
//         }
//       } else {
//         initLocation();
//       }
//     } else {
//       emit(state.copyWith(status: LocationStatus.serviceEnabled));
//     }
//   }

//   void checkPermission() async {
//     try {
//       LocationPermission permission = await Geolocator.checkPermission();
//       switch (permission) {
//         case LocationPermission.always:
//           onPermissionSuccess();
//           break;
//         case LocationPermission.whileInUse:
//           if (_isMerchantApp) {
//             emit(state.copyWith(status: LocationStatus.permissionDenied));
//           } else {
//             onPermissionSuccess();
//           }
//           break;
//         case LocationPermission.denied:
//           permission = await Geolocator.requestPermission();
//           if (permission == LocationPermission.deniedForever) {
//             emit(
//                 state.copyWith(status: LocationStatus.permissionDeniedForever));
//           } else {
//             checkPermission();
//           }
//           break;
//         case LocationPermission.deniedForever:
//           emit(state.copyWith(status: LocationStatus.permissionDeniedForever));
//           break;
//         case LocationPermission.unableToDetermine:
//           emit(state.copyWith(status: LocationStatus.error));
//           break;
//       }
//     } catch (_) {
//       emit(state.copyWith(status: LocationStatus.error));
//     }
//   }

//   void appStarted() async {
//     try {
//       if (_userRepository.user!['MERCH_ID'] != null) {
//         checkPermission();
//       } else {
//         emit(state.copyWith(status: LocationStatus.serviceDisabled));
//       }
//     } catch (_) {
//       emit(state.copyWith(status: LocationStatus.error));
//     }
//   }

//   void acceptOrder() async {
//     try {
//       emit(state.copyWith(orderCount: state.orderCount + 1));
//       emitLocation();
//     } catch (_) {
//       emit(state.copyWith(status: LocationStatus.error));
//     }
//   }

//   void markAsDelivered() async {
//     try {
//       if (state.orderCount > 0) {
//         emit(state.copyWith(orderCount: state.orderCount - 1));
//         emitLocation();
//       }
//     } catch (_) {
//       emit(state.copyWith(status: LocationStatus.error));
//     }
//   }

//   void openSettings() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.always) {
//       await Geolocator.openLocationSettings();
//     } else if (permission == LocationPermission.whileInUse) {
//       permission = await Geolocator.requestPermission();
//     } else {
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.deniedForever) {
//           await Geolocator.openAppSettings();
//         }
//       }
//     }
//   }
// }
