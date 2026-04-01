# `create_app` (App Generator CLI)

This package provides a Dart CLI that scaffolds a basic Flutter app wired to this core package.

## Install / run

### From a local checkout (recommended for development)

From the `meye/` repo root:

```bash
dart run meye:create_app
```

### From pub.dev (global install)

```bash
dart pub global activate meye
create_app
```

## Prompts (interactive)

- **Project name**: Must match `^[a-z][a-z0-9_]*$`
- **Output directory**: Defaults to `./<project_name>`
- **Organization**: Defaults to `com.example`
- **Include auth scaffolding?**: Defaults to `n`

## Flags

- **`--platforms`**: Comma-separated platforms passed to `flutter create`
  - Example: `--platforms android,ios,web`
- **`--local <path>`**: Force local path dependency to the core package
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

