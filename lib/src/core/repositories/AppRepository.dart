import 'dart:async';

import 'package:misrut_core/misrut_core.dart';

class AppRepository {
  final APIRepository _apiRepository;
  final _controller = StreamController<AppStatus>.broadcast();
  final Future<Map?> Function(APIRepository apiRepository) _getAppConfig;

  Map? _appConfig;

  Stream<AppStatus> get status => _controller.stream;

  AppRepository({
    required APIRepository apiRepository,
    required Future<Map?> Function(APIRepository apiRepository) getAppConfig,
  })  : _appConfig = null,
        _getAppConfig = getAppConfig,
        _apiRepository = apiRepository;

  Map? get appConfig => _appConfig;

  void init() async {
    _controller.sink.add(AppStatus.uninitialized);
  }

  void updateStatus(AppStatus newStatus) {
    _controller.sink.add(newStatus);
  }

  Future<Map?> getAppConfig() async {
    Map? appConfig = await _getAppConfig(_apiRepository);
    if (appConfig == null) return null;
    _appConfig = appConfig["data"];
    return _appConfig;
  }
}
