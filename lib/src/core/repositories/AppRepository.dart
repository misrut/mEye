import 'dart:async';

import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

class AppRepository {
  final APIRepository _apiRepository;
  final _controller = StreamController<AppStatus>.broadcast();
  AppStatus status = AppStatus.uninitialized;

  Map? _appConfig;
  MiFactory miFactory;
  Map<String, MiAction> customActions;
  Widget? loadingWidget;
  Widget? pageLoadingWidget;

  Stream<AppStatus> get statusStream => _controller.stream;

  final Future<Map?> Function(APIRepository apiRepository) _getAppConfig;

  AppRepository({
    required APIRepository apiRepository,
    required Future<Map?> Function(APIRepository apiRepository) getAppConfig,
    Map<String, IMiWidgetBuilder> customComponents = const {},
    Map<String, Widget Function(ComponentConfig)> newBuilders = const {},
    this.customActions = const {},
    this.loadingWidget,
    this.pageLoadingWidget,
  })  : _appConfig = null,
        _getAppConfig = getAppConfig,
        _apiRepository = apiRepository,
        miFactory = MiFactory.custom(
          additionalBuilders: customComponents,
          additionalNewBuilders: newBuilders,
        );

  Map? get appConfig => _appConfig;

  void init() async {
    updateStatus(AppStatus.uninitialized);
  }

  void working() async {
    updateStatus(AppStatus.working);
  }

  void error() async {
    updateStatus(AppStatus.error);
  }

  void updateStatus(AppStatus newStatus) {
    status = newStatus;
    _controller.sink.add(status);
  }

  Future<Map?> getAppConfig() async {
    Map? appConfig = await _getAppConfig(_apiRepository);
    _appConfig = appConfig;
    return _appConfig;
  }

  void clear() async {
    _appConfig = null;
  }
}
