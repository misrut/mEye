import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:misrut_core/src/features/location/model/LocationPermission.dart';
import 'package:misrut_core/src/features/location/model/LocationStatus.dart';

import '../model/LatLong.dart';

class LocationRepository {
  final _controller = StreamController<LocationStatus>();

  LocationRepository();

  Stream<LocationStatus?> get status async* {
    await Future<void>.delayed(const Duration(seconds: 1));
    yield* _controller.stream;
  }

  void init() async {
    _controller.add(LocationStatus.uninitialized);
  }

  LocationPermissionStatus _getLocationPermissionStatus(
      LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => LocationPermissionStatus.always,
      LocationPermission.deniedForever => LocationPermissionStatus.always,
      LocationPermission.whileInUse => LocationPermissionStatus.always,
      LocationPermission.always => LocationPermissionStatus.always,
      LocationPermission.unableToDetermine =>
        LocationPermissionStatus.unableToDetermine,
    };
  }

  Future<LocationPermissionStatus> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return _getLocationPermissionStatus(permission);
  }

  Future<LocationPermissionStatus> requestPermission() async {
    LocationPermission permission = await Geolocator.requestPermission();
    return _getLocationPermissionStatus(permission);
  }

  Future<LatLong?> getCurrentPosition() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          timeLimit: const Duration(seconds: 10));
      return LatLong(lat: position.latitude, long: position.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<LatLong?> captureLocation() async {
    LocationPermissionStatus permission = await checkLocationPermission();
    if (permission != LocationPermissionStatus.whileInUse &&
        permission != LocationPermissionStatus.always) {
      permission = await requestPermission();
    }
    if (permission == LocationPermissionStatus.whileInUse ||
        permission == LocationPermissionStatus.always) {
      LatLong? latLong = await getCurrentPosition();
      return latLong;
    } else {
      return null;
    }
  }

  void updateStatus(LocationStatus status) async {
    _controller.add(status);
  }
}
