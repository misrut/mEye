import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';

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
    Map<String, MiAction> customActions = const {},
    this.loadingWidget,
    this.pageLoadingWidget,
    List<MiExtension> extensions = const [],
  })  : _appConfig = null,
        _getAppConfig = getAppConfig,
        _apiRepository = apiRepository,
        // Initializers run in order: the factory call installs the extensions,
        // so the customActions merge below reads the installed registry.
        miFactory = _installExtensionsAndCreateFactory(
          extensions: extensions,
          customComponents: customComponents,
          newBuilders: newBuilders,
        ),
        customActions = {
          ...MiExtensionRegistry.current.actions,
          ...customActions,
        };

  /// Installs [extensions] into [MiExtensionRegistry] (replacing any previous
  /// install) and builds the [MiFactory] with the extension builders merged in.
  static MiFactory _installExtensionsAndCreateFactory({
    required List<MiExtension> extensions,
    required Map<String, IMiWidgetBuilder> customComponents,
    required Map<String, Widget Function(ComponentConfig)> newBuilders,
  }) {
    MiExtensionRegistry.install(extensions);
    final installed = MiExtensionRegistry.current;
    return MiFactory.custom(
      // The host app's own entries win over those from installed extensions.
      additionalBuilders: {...installed.builders, ...customComponents},
      additionalNewBuilders: {...installed.newBuilders, ...newBuilders},
    );
  }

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
