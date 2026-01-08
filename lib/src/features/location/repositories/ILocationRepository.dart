import 'dart:async';

import 'package:flutter/foundation.dart';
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
    await checkPermission();
    await determineLocationStatus();
  }

  Future<LocationStatus> determineLocationStatus() async {
    LocationStatus status = locationStatus;
    if (locationPermissionStatus ==
        LocationPermissionStatus.unableToDetermine) {
      status = LocationStatus.error;
    } else if (deniedPermissions.contains(locationPermissionStatus)) {
      status = LocationStatus.permissionDenied;
    } else {
      bool locationEnabled = await isLocationEnabled();
      if (locationEnabled) {
        status = LocationStatus.enabled;
      } else {
        status = LocationStatus.disabled;
      }
    }
    updateStatus(status);
    return status;
  }

  List<LocationPermissionStatus> get deniedPermissions => [
        LocationPermissionStatus.denied,
        LocationPermissionStatus.deniedForever,
      ];

  Future<LocationPermissionStatus> checkPermission() async {
    LocationPermissionStatus locationPermissionStatus =
        _getLocationPermissionStatus(await Geolocator.checkPermission());
    updatePermissionStatus(locationPermissionStatus);
    return locationPermissionStatus;
  }

  Future<LocationPermissionStatus> requestPermission() async {
    LocationPermissionStatus locationPermissionStatus =
        _getLocationPermissionStatus(await Geolocator.requestPermission());
    updatePermissionStatus(locationPermissionStatus);
    return locationPermissionStatus;
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<LocationStatus> requestPermissionAndUpdateStatus() async {
    LocationPermissionStatus locationPermissionStatus =
        _getLocationPermissionStatus(await Geolocator.requestPermission());
    updatePermissionStatus(locationPermissionStatus);
    return determineLocationStatus();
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
      Position position;
      if (kIsWeb) {
        position = await Geolocator.getCurrentPosition(
          locationSettings: WebSettings(
            timeLimit: Duration(seconds: 10),
          )
        );
      } else {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            timeLimit: Duration(seconds: 20),
          ),
        );
      }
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
      permission = await checkPermission();
      if (permission == LocationPermissionStatus.whileInUse ||
          permission == LocationPermissionStatus.always) {
        LatLong? latLong = await getCurrentPosition();
        return latLong;
      } else {
        return null;
      }
    } catch (e) {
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
