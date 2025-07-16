import 'dart:async';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/ColorHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/theme/ITheme.dart';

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
    return ColorScheme(
      brightness: Brightness.light,
      primary: get('primary')!,
      onPrimary: get('onPrimary')!,
      primaryContainer: get('primaryContainer'),
      onPrimaryContainer: get('onPrimaryContainer'),
      primaryFixed: get('primaryFixed'),
      primaryFixedDim: get('primaryFixedDim'),
      onPrimaryFixed: get('onPrimaryFixed'),
      onPrimaryFixedVariant: get('onPrimaryFixedVariant'),
      secondary: get('secondary')!,
      onSecondary: get('onSecondary')!,
      secondaryContainer: get('secondaryContainer'),
      onSecondaryContainer: get('onSecondaryContainer'),
      secondaryFixed: get('secondaryFixed'),
      secondaryFixedDim: get('secondaryFixedDim'),
      onSecondaryFixed: get('onSecondaryFixed'),
      onSecondaryFixedVariant: get('onSecondaryFixedVariant'),
      tertiary: get('tertiary'),
      onTertiary: get('onTertiary'),
      tertiaryContainer: get('tertiaryContainer'),
      onTertiaryContainer: get('onTertiaryContainer'),
      tertiaryFixed: get('tertiaryFixed'),
      tertiaryFixedDim: get('tertiaryFixedDim'),
      onTertiaryFixed: get('onTertiaryFixed'),
      onTertiaryFixedVariant: get('onTertiaryFixedVariant'),
      error: get('error')!,
      onError: get('onError')!,
      errorContainer: get('errorContainer'),
      onErrorContainer: get('onErrorContainer'),
      surface: get('surface')!,
      onSurface: get('onSurface')!,
      surfaceDim: get('surfaceDim'),
      surfaceBright: get('surfaceBright'),
      surfaceContainerLowest: get('surfaceContainerLowest'),
      surfaceContainerLow: get('surfaceContainerLow'),
      surfaceContainer: get('surfaceContainer'),
      surfaceContainerHigh: get('surfaceContainerHigh'),
      surfaceContainerHighest: get('surfaceContainerHighest'),
      onSurfaceVariant: get('onSurfaceVariant'),
      outline: get('outline'),
      outlineVariant: get('outlineVariant'),
      shadow: get('shadow'),
      scrim: get('scrim'),
      inverseSurface: get('inverseSurface'),
      onInverseSurface: get('onInverseSurface'),
      inversePrimary: get('inversePrimary'),
      surfaceTint: get('surfaceTint'),
    );
  }
}
