import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/ColorHelper.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/features/theme/ITheme.dart';

class ThemeRepository {
  ITheme theme;
  ColorHelper helper = ColorHelper(themeData: {});
  Map _currentThemeData;

  final _controller = StreamController<Map?>.broadcast();

  ThemeRepository({
    this.theme = const ITheme(),
  })  : _currentThemeData = theme.themeData,
        helper = ColorHelper(
          themeData: theme.themeData['colors'] ?? theme,
        );

  Map get themeData => _currentThemeData;

  Stream<Map?> get stream => _controller.stream;

  void setTheme(Map? data) {
    if (data == null) return;
    _currentThemeData = data;
    if (_currentThemeData['colors'] != null) {
      helper = ColorHelper(themeData: _currentThemeData['colors']);
    }
    _controller.sink.add(data);
  }

  Map? getComponentTheme({required String componentName}) {
    return _currentThemeData['components']?[componentName];
  }

  E? getDefaultFromComponentTheme<T, E>(
      {required Param<T, E> param, required String componentName}) {
    return _currentThemeData['components']?[componentName]?[param.key];
  }

  Future<Map?> getTheme() async {
    return _controller.stream.last;
  }

  Color? get(String? color) {
    return helper.get(color);
  }

  ColorScheme getColorScheme() {
    // New apps may provide only a small palette. Fall back to a safe Material
    // ColorScheme and overlay any provided values.
    final seed = get('primary') ?? const Color(0xFF1565C0);
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );

    return base.copyWith(
      primary: get('primary') ?? base.primary,
      onPrimary: get('onPrimary') ?? base.onPrimary,
      primaryContainer: get('primaryContainer') ?? base.primaryContainer,
      onPrimaryContainer: get('onPrimaryContainer') ?? base.onPrimaryContainer,
      secondary: get('secondary') ?? base.secondary,
      onSecondary: get('onSecondary') ?? base.onSecondary,
      secondaryContainer: get('secondaryContainer') ?? base.secondaryContainer,
      onSecondaryContainer: get('onSecondaryContainer') ?? base.onSecondaryContainer,
      tertiary: get('tertiary') ?? base.tertiary,
      onTertiary: get('onTertiary') ?? base.onTertiary,
      tertiaryContainer: get('tertiaryContainer') ?? base.tertiaryContainer,
      onTertiaryContainer: get('onTertiaryContainer') ?? base.onTertiaryContainer,
      error: get('error') ?? base.error,
      onError: get('onError') ?? base.onError,
      errorContainer: get('errorContainer') ?? base.errorContainer,
      onErrorContainer: get('onErrorContainer') ?? base.onErrorContainer,
      surface: get('surface') ?? base.surface,
      onSurface: get('onSurface') ?? base.onSurface,
      onSurfaceVariant: get('onSurfaceVariant') ?? base.onSurfaceVariant,
      outline: get('outline') ?? base.outline,
      outlineVariant: get('outlineVariant') ?? base.outlineVariant,
      shadow: get('shadow') ?? base.shadow,
      scrim: get('scrim') ?? base.scrim,
      inverseSurface: get('inverseSurface') ?? base.inverseSurface,
      onInverseSurface: get('onInverseSurface') ?? base.onInverseSurface,
      inversePrimary: get('inversePrimary') ?? base.inversePrimary,
      surfaceTint: get('surfaceTint') ?? base.surfaceTint,
    );
  }
}
