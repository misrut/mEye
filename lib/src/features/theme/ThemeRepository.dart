import 'dart:async';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/ColorHelper.dart';
import 'package:misrut_core/src/features/theme/ITheme.dart';

class ThemeRepository {
  ITheme theme;
  ColorHelper helper = ColorHelper(themeData: {});
  Map<String, dynamic> _currentThemeData;

  final _controller = StreamController<Map<String, dynamic>?>.broadcast();

  ThemeRepository({
    this.theme = const ITheme(),
  })  : _currentThemeData = theme.themeData,
        helper = ColorHelper(
          themeData: theme.themeData['colors'] ?? theme,
        );

  Map<String, dynamic> get themeData => _currentThemeData;

  Stream<Map<String, dynamic>?> get stream => _controller.stream;

  void setTheme(Map<String, dynamic> data) {
    _currentThemeData = data;
    helper = ColorHelper(themeData: _currentThemeData['colors']);
    _controller.sink.add(data);
  }

  Future<Map<String, dynamic>?> getTheme() async {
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
      secondary: get('secondary')!,
      onSecondary: get('onSecondary')!,
      secondaryContainer: get('secondaryContainer'),
      onSecondaryContainer: get('onSecondaryContainer'),
      tertiary: get('tertiary'),
      onTertiary: get('onTertiary'),
      tertiaryContainer: get('tertiaryContainer'),
      onTertiaryContainer: get('onTertiaryContainer'),
      error: get('error')!,
      onError: get('onError')!,
      errorContainer: get('errorContainer'),
      onErrorContainer: get('onErrorContainer'),
      background: get('background')!,
      onBackground: get('onBackground')!,
      surface: get('surface')!,
      onSurface: get('onSurface')!,
      surfaceVariant: get('surfaceVariant'),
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
