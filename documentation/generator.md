# Create App Generator

Scaffolds new Flutter apps pre-configured with mEye core package, JSON-driven routing, and optional auth. Invoked via `dart run meye:create_app`.

## Entry Point

### CreateAppCommand

CLI tool that prompts for app name, output directory, organization, and auth preference. Runs `flutter create`, patches pubspec/platform config, writes templates, generates app_config.

**Location:** `bin/create_app.dart`, `lib/src/generator/create_app_command.dart`

**Key flags:**
- `--name` — app package name (required; lowercase, no reserved words)
- `--out` — output directory (default: cwd/name)
- `--org` — reverse-domain org ID (required; e.g., com.mycompany)
- `--auth` — include login/auth scaffolding (default false)
- `--platforms` — comma-separated platforms for flutter create
- `--android-min-sdk` — force Android minSdk (overrides plugin detection)
- `--no-interactive` — use flags/defaults, no prompts

**Sequence:** preflight checks → flutter create → patch pubspec → write templates → AppConfigGenerator → pub get/upgrade → iOS/Android post-config

**Gotchas:** output dir must not exist; mEye package root found via MEYE_PACKAGE_ROOT env, package_config.json, or pubspec walk

## Templates & Code Generation

### TemplateEngine

Simple variable substitution (`{{varName}}` → string) for template files.

**Location:** `lib/src/generator/template_engine.dart`

- `render(template, variables)` — replaces `{{key}}` with values
- `writeFile(root, relativePath, content, variables)` — renders, creates dirs, writes to disk

### Template Sets

Three template groups define the scaffolded app structure.

**Locations:**
- `lib/src/generator/templates/auth_templates.dart` — login page, auth flow, MyAuthRepository
- `lib/src/generator/templates/no_auth_templates.dart` — main.dart/app.dart/router without auth
- `lib/src/generator/templates/shared_templates.dart` — theme.dart, app_config.json, Python scripts

**Template variables:**
- `{{projectPackageName}}` — new app's package (e.g., my_app)
- `{{corePackageName}}` — mEye package name (meye)
- `{{coreDependencyYaml}}` — version string (^3.1.3) or path override
- `{{appServiceKey}}` — package name with underscores stripped (myapp)

**Gotchas:** templates are raw Dart strings (r"""...""") with literal `{{...}}` placeholders; no conditional rendering

### AppConfigGenerator

Discovers route JSON files (app_config/routes/*/page.json), merges metadata, outputs unified app_config.json and inline Dart string.

**Location:** `lib/src/generator/app_config_generator.dart`

- Scans `app_config/routes/` recursively for page.json files
- Converts filesystem paths to route segments: `[param]` → `:param`
- Merges page-level metadata into page's metadata object
- Outputs ordered routes (respects routesOrder, then alphabetical, wildcard last)
- Generates `app_config/generated/app_config.json` and `app_config/generated/app_config.g.dart`

**Gotchas:** routes with `/:` or `:prefix` sort last (GoRouter precedence); page.json must have `{"page": {...}}` key; relative path `[param]` syntax only (no literals in brackets)

## Dependency & Platform Management

### PubspecPatcher

Injects mEye core and framework dependencies into generated app's pubspec.yaml; propagates core's dependency_overrides.

**Location:** `lib/src/generator/pubspec_patcher.dart`

- Adds `meye:` with resolved spec (version or path)
- Adds `go_router`, `flutter_bloc`, `dio` (required)
- Copies core's `dependency_overrides:` block to prevent version skew

**Gotchas:** runs after flutter create but before pub get; must locate core package root first

### Platform Configuration (in CreateAppCommand)

**Android:** Derives minSdk from plugin dependencies (AndroidManifest.xml, build.gradle/kts); detects Flutter's pinned NDK version and verifies installation; adds core library desugaring. Preflight checks run before flutter create; post-create patching after plugin resolution.

**iOS:** Derives deployment target from plugin podspecs; patches Podfile platform line (handles both commented and uncommented) and sets IPHONEOS_DEPLOYMENT_TARGET in build config.

**Gotchas:** NDK preflight detects broken installations (incomplete downloads); minSdk derived from plugin manifests after plugin resolution; iOS patches apply before pub get so deployment target is set early

## Files & Structure

Scaffolded app structure (after generation):
- `main.dart` — entry point, initializes cubit/repositories
- `app.dart` — MaterialApp wrapper, theme injection
- `router/router.dart` — GoRouter configuration
- `theme/theme.dart` — ITheme subclass (extends mEye's theme system)
- `app_config/app_config.json` — app metadata, routes order, data
- `app_config/routes/<path>/page.json` — page definitions (merged into generated app_config)
- `app_config/generated/app_config.json` — final merged config (auto-generated)
- `app_config/generated/app_config.g.dart` — inline JSON string (auto-generated)
- `repositories/MyAPIRepository.dart`, `MyAuthRepository.dart`, `MyUserRepository.dart` — stubs for API, auth, user data
- `scripts/app_config.py`, `watch_app_config.py` — Python utilities for app config validation/watch (optional)

**Auth variant only:**
- `screens/auth/LoginPage/LoginPage.dart` — login UI
- `screens/auth/LoginPage/LoginCubit.dart` — auth state management

## Workflows

### Generate a new app with auth:
```bash
dart run meye:create_app
# Prompts: project name, output dir, org, auth? (y/n)
# Generates app with login flow and auth repositories
```

### Non-interactive (CI):
```bash
dart run meye:create_app --name my_app --out /tmp/my_app --org com.example --auth --no-interactive
```

### Use local meye path (development):
```bash
dart run meye:create_app --name my_app --local /path/to/meye/checkout
```

### Force Android minSdk:
```bash
dart run meye:create_app --name my_app --org com.example --android-min-sdk 24
```
