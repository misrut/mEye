import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:misrut_core/src/features/location/model/LatLong.dart';
import 'package:misrut_core/src/features/location/model/LocationPermission.dart';
import 'package:misrut_core/src/features/location/model/LocationStatus.dart';

export 'package:misrut_core/src/features/location/model/LocationPermission.dart';
export 'package:misrut_core/src/features/location/model/LocationStatus.dart';

abstract class ILocationRepository {
  LocationStatus locationStatus;
  LocationPermissionStatus locationPermissionStatus;

  final locationStatusController = StreamController<LocationStatus>.broadcast();
  final locationPermissionStatusController =
      StreamController<LocationPermissionStatus>.broadcast();

  ILocationRepository()
      : locationStatus = LocationStatus.uninitialized,
        locationPermissionStatus = LocationPermissionStatus.unableToDetermine;

  Stream<LocationStatus?> get statusStream => locationStatusController.stream;

  Stream<LocationPermissionStatus?> get statusPermissionStream =>
      locationPermissionStatusController.stream;

  Future<void> init() async {
    LocationPermissionStatus locationPermissionStatus = await checkPermission();
    updatePermissionStatus(locationPermissionStatus);
    LocationStatus locationStatus =
        await determineLocationStatus(locationPermissionStatus);
    updateStatus(locationStatus);
  }

  Future<LocationStatus> determineLocationStatus(
      LocationPermissionStatus permission) async {
    if (permission == LocationPermissionStatus.unableToDetermine) {
      return LocationStatus.error;
    }
    if (deniedPermissions.contains(permission)) {
      return LocationStatus.permissionDenied;
    }
    bool locationEnabled = await isLocationEnabled();
    if (!locationEnabled) {
      return LocationStatus.disabled;
    }
    return LocationStatus.enabled;
  }

  List<LocationPermissionStatus> get deniedPermissions => [
        LocationPermissionStatus.denied,
        LocationPermissionStatus.deniedForever,
      ];

  Future<LocationPermissionStatus> checkPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return _getLocationPermissionStatus(permission);
  }

  Future<LocationPermissionStatus> requestPermission() async {
    return _getLocationPermissionStatus(await Geolocator.requestPermission());
  }

  Future<LocationStatus> requestPermissionAndUpdateStatus() async {
    LocationPermissionStatus locationPermissionStatus =
        _getLocationPermissionStatus(await Geolocator.requestPermission());
    updatePermissionStatus(locationPermissionStatus);
    return determineLocationStatus(locationPermissionStatus);
  }

  // Future<LocationPermissionStatus> requestService() async {
  //   LocationPermission permission = await Geolocator.requestPermission();
  //   return _getLocationPermissionStatus(permission);
  // }

  Future<bool> isLocationEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LatLong?> getCurrentPosition() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          timeLimit: const Duration(seconds: 5));
      return LatLong(lat: position.latitude, long: position.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<LatLong?> captureLocation() async {
    try {
      LocationPermissionStatus permission = await checkPermission();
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
    } catch (_) {
      return null;
    }
  }

  void updateStatus(LocationStatus newLocationStatus) async {
    locationStatus = newLocationStatus;
    locationStatusController.sink.add(newLocationStatus);
  }

  void updatePermissionStatus(
      LocationPermissionStatus newLocationPermissionStatus) async {
    locationPermissionStatus = newLocationPermissionStatus;
    locationPermissionStatusController.sink.add(newLocationPermissionStatus);
  }

  LocationPermissionStatus _getLocationPermissionStatus(
      LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => LocationPermissionStatus.denied,
      LocationPermission.deniedForever =>
        LocationPermissionStatus.deniedForever,
      LocationPermission.whileInUse => LocationPermissionStatus.whileInUse,
      LocationPermission.always => LocationPermissionStatus.always,
      LocationPermission.unableToDetermine =>
        LocationPermissionStatus.unableToDetermine,
    };
  }
}
