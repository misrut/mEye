# Theme Architecture

## ThemeCubit

**Location:** `lib/src/features/theme/ThemeCubit.dart`

- Extends Cubit<ThemeState>
- Takes ThemeRepository in constructor; subscribes to `repository.stream`
- `updateTheme(Map?)` — callback; emits new ThemeState with updated themeData
- Unsubscribes on close()

## ThemeState

**Location:** `lib/src/features/theme/ThemeState.dart`

Immutable state holding:
- `themeData` — full theme map (colors, components, textField config)
- `themeMode` — enum: Light or Dark
- `copyWith()` — returns new state with overrides
- Extends Equatable for efficient comparison

## ThemeRepository

**Location:** `lib/src/features/theme/ThemeRepository.dart`

- Holds ITheme instance and ColorHelper
- `stream` — broadcast StreamController<Map?>; emits on setTheme()
- `themeData` getter — current theme map
- `setTheme(Map?)` — updates _currentThemeData, recreates ColorHelper if colors exist, broadcasts to stream
- `get(String? color)` — resolves hex color to Color via ColorHelper
- `getComponentTheme(String)` — fetch theme config for specific component (e.g., "textfield")
- `getColorScheme()` — builds Material ColorScheme from palette + falls back to Material 3 defaults

## ITheme

**Location:** `lib/src/features/theme/ITheme.dart`

Provides default theme data (getter: `themeData`). Default palette includes:
- Core Material 3: primary, secondary, tertiary, error (+ containers, on-variants)
- App-specific: accent (green), red, text shades (t1–t5), disabled, white, black, transparent
- Surface variants: surfaceContainer, surfaceContainerHigh, etc.
- Shadow colors: cardShadow, cardShadowGreen

Host apps override to inject custom palette:

```dart
class MyTheme extends ITheme {
  @override Map get themeData => {
    "colors": { "primary": "#FF6B00", ... },
    "textField": { "fontSize": 16, ... },
  };
}
```

Then instantiate: `ThemeRepository(theme: MyTheme())`

## ColorHelper

Resolves color strings (hex `#RRGGBB` or named colors) to Dart Color objects. Used internally by ThemeRepository; not exposed directly to UI (use `resolveColor()` on MiCubit instead).
