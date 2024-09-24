import 'dart:async';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';
import 'package:misrut_core/src/features/location/repositories/ILocationRepository.dart';

abstract class IDeliveryRepository {
  final ILocationRepository locationRepository;
  final APIRepository apiRepository;
  final IUserRepository userRepository;

  int orderCount;

  IDeliveryRepository({
    required this.locationRepository,
    required this.apiRepository,
    required this.userRepository,
    this.orderCount = 0,
  });

  Future<void> init() async {
    try {
      orderCount = await getOrderCount();
      emitLocation();
    } catch (_) {
      // updateStatus(LocationStatus.error);
    }
  }

  Future<int> getOrderCount();

  void emitLocation();

  Future<void> acceptOrder() async {
    try {
      orderCount += 1;
      emitLocation();
    } catch (_) {
      // updateStatus(LocationStatus.error);
    }
  }

  Future<void> markAsDelivered() async {
    try {
      if (orderCount > 0) {
        orderCount -= 1;
        emitLocation();
      }
    } catch (_) {
      // updateStatus(LocationStatus.error);
    }
  }

  void clear() async {
    orderCount = 0;
  }
}
