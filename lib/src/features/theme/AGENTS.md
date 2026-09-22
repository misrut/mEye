# Theme — rules

Load when: editing theming (both lib/src/features/theme/ and lib/src/theme/).

Centralized theme configuration split across two directories: feature (ThemeCubit, ThemeState, ThemeRepository) and utilities (CustomTheme, ColorHelper, theme models). State management via Cubit; color lookups via static helpers.

## Conventions

- **Feature cubit:** ThemeCubit extends MiCubit, listens to ThemeRepository.stream, emits ThemeState on updates; ThemeState immutable with copyWith, holds themeData (Map) and themeMode (Light/Dark).
- **Repository pattern:** ThemeRepository manages theme Map via StreamController; `setTheme()` updates and recreates ColorHelper; `get(String? color)` resolves hex/named colors; `getComponentTheme()` fetches theme for specific UI component.
- **Default provider:** ITheme getter `themeData` returns Material 3 palette (primary, secondary, tertiary, containers, surfaces, etc.) and component-specific config (e.g., textField).
- **Utility layer:** lib/src/theme/theme.dart CustomTheme class with static getters (bgColor, accent, green, red, t1-t5, disabled, black, white) calling `get(String)` for hex parsing; fallback to #000000.
- **Color model:** ThemeModel exists as stub; reserved for serialization/deserialization.

## Reference docs

See documentation/features/simple-features.md § Theme for field names (corePrimary, primary, secondary, error, surface), Material 3 spec alignment, and color fallback behavior.
