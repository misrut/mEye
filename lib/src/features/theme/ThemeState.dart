part of 'ThemeCubit.dart';

class ThemeState extends Equatable {
  final Map<String, dynamic>? themeData;
  final ThemeMode themeMode;

  const ThemeState({
    this.themeData,
    this.themeMode = ThemeMode.light,
  });

  ThemeState copyWith({
    Map<String, dynamic>? themeData,
    ThemeMode? themeMode,
  }) {
    return ThemeState(
      themeData: themeData ?? this.themeData,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => [themeData, themeMode];
}

enum ThemeMode { light, dark }
