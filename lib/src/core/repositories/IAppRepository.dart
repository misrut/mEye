import 'dart:async';

import 'package:misrut_core/misrut_core.dart';

abstract class AppRepository {
  final APIRepository apiRepository;
  final controller = StreamController<AppStatus>.broadcast();

  AppStatus status = AppStatus.uninitialized;
  Map? appConfig;

  Stream<AppStatus> get statusStream => controller.stream;

  AppRepository({
    required this.apiRepository,
    this.appConfig,
  });

  void init() async {
    updateStatus(AppStatus.uninitialized);
  }

  void ready() async {
    updateStatus(AppStatus.working);
  }

  void updateStatus(AppStatus newStatus) {
    status = newStatus;
    controller.sink.add(status);
  }

  FutureOr<Map?> getAppConfig();
}
