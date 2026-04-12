# `create_app` (App Generator CLI)

This package provides a Dart CLI that scaffolds a basic Flutter app wired to this core package.

## Prerequisites

- **Flutter** `>=3.41.0`
- **Dart** `>=3.11.0 <4.0.0`

The generator shells out to `flutter create`, `flutter pub get`, and `flutter pub upgrade`, so the active `flutter` on your `PATH` must meet the same floor as the published `meye` package (see the root `pubspec.yaml` `environment`).

## Android NDK preflight

If the scaffold includes **Android** (default, or when `--platforms` lists `android`), `create_app` runs a **preflight** before `flutter create`:

1. **Android SDK location** — Uses `ANDROID_SDK_ROOT` or `ANDROID_HOME`, then common defaults (`~/Library/Android/sdk` on macOS, `~/Android/Sdk` on Linux).
2. **Required NDK version** — Read from your installed Flutter SDK (same pin Gradle uses).
3. **Install health** — The folder `$ANDROID_SDK_ROOT/ndk/<version>` must exist **and** contain `source.properties`. A directory left over from a failed download counts as **broken**, not installed.

If the check fails, the CLI prints **ready-to-run** commands:

- **Missing NDK:** install with `sdkmanager` using the **full path** resolved under your SDK (e.g. `.../cmdline-tools/latest/bin/sdkmanager`), because `sdkmanager` is usually **not** on `PATH`.
- **Broken NDK:** remove the incomplete folder first (`rm -rf` on macOS/Linux, `rd /s /q` on Windows), then run the same `sdkmanager --install "ndk;<version>"` line.

You can always install or repair the NDK from **Android Studio → SDK Manager → SDK Tools → NDK (Side by side)** instead. After fixing, run `create_app` again.

## Install / run

### From a local checkout (recommended for development)

From the `meye/` repo root:

```bash
dart run meye:create_app
```

### From pub.dev (global install)

```bash
# Latest published meye
dart pub global activate meye

# Pin a version (CI, scripts, or matching a host app)
dart pub global activate meye 3.1.2
```

Run the scaffold command:

```bash
create_app
```

If `create_app` is not found, add Pub’s global binaries directory to your `PATH` (printed after `activate`, commonly `~/.pub-cache/bin` on macOS/Linux), or run:

```bash
dart pub global run meye:create_app
```

**Troubleshooting:** If you still see `could not locate package root (pubspec.yaml)`, use **meye 3.1.1+**, or set `MEYE_PACKAGE_ROOT` to the directory that contains `meye`’s `pubspec.yaml` (e.g. a git clone path).

## Prompts (interactive)

- **Project name**: Must match `^[a-z][a-z0-9_]*$`
- **Output directory**: Defaults to `./<project_name>`
- **Organization**: Defaults to `com.example`
- **Include auth scaffolding?**: Defaults to `n`

## Flags

- **`--platforms`**: Comma-separated platforms passed to `flutter create`
  - Example: `--platforms android,ios,web`
- **`--local <path>`**: Force local path dependency to the core package instead of pub.dev
- **`--no-interactive`**: Non-interactive mode (requires you pass `--name`, optional `--out`, `--org`, `--auth`)

Example:

```bash
dart run meye:create_app --no-interactive --name my_app --out ./my_app --org com.example --auth
```

## What gets generated

Always:

- `lib/theme/theme.dart` (blue/white Material 3 palette; extends `ITheme`)
- `lib/app_config/app_config.json`
- `lib/app_config/routes/home/page.json`
- `lib/app_config/generated/app_config.json` (merged)
- `lib/app_config/generated/app_config.g.dart` (`String app_configPageJson = r'''...''';`)
- `scripts/app_config.py` and `scripts/watch_app_config.py`
- `lib/router/router.dart`
- `lib/main.dart` and `lib/app.dart`
- `ios/Podfile` patched to `platform :ios, '15.0'` and `IPHONEOS_DEPLOYMENT_TARGET = 15.0` in `post_install` (when iOS platform is generated)

Auth variant additionally generates:

- `lib/repositories/MyAuthRepository.dart`
- `lib/repositories/MyUserRepository.dart`
- `lib/repositories/MyAPIRepository.dart`

## Editing app config later

- Edit `lib/app_config/app_config.json` or any `lib/app_config/routes/**/page.json`
- Re-merge and regenerate:

```bash
python scripts/app_config.py merge
python scripts/watch_app_config.py
```

The generated app already includes a prebuilt `app_config.g.dart`, so it compiles even without Python installed.
