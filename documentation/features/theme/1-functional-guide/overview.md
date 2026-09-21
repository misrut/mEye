# Theme Overview

## What It Does

Theme manages color palettes (Material 3) and component styling from a single source. ITheme provides default green + Material colors; ThemeRepository holds current theme map and streams updates. ThemeCubit listens to repository and emits ThemeState for UI consumers. Color resolution helpers transform hex strings to Color objects.

## Why It's Isolated

Colors and theming are app-wide but rarely change mid-session. Isolating theme into Cubit + Repository pattern lets host apps swap entire theme at runtime (e.g., light/dark mode, white-label rebrand) without rebuilding the app. ITheme contract lets subclasses override default colors.

## Real Usage

Host app subclasses ITheme to define custom palette (or uses default green). On app start, ThemeRepository.setTheme() broadcasts initial theme. UI widgets resolve colors via `resolveColor('primary')` (goes to theme helper). ThemeCubit listens to changes; any call to `setTheme()` emits new ThemeState, triggering rebuilds.
