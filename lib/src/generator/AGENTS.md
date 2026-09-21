# Create App Generator — rules

Load when: editing the create_app scaffolding tool (lib/src/generator/ or bin/create_app.dart).

## What It Does

The create_app generator is a **host-app scaffolding tool** that bootstraps new Flutter applications pre-configured to use the mEye core package. It is invoked via `dart run meye:create_app` (entry point: bin/create_app.dart) and runs as an interactive CLI or in non-interactive mode (for CI/automation).

The tool generates a complete Flutter app skeleton—including main.dart, app.dart, router, theme, repositories, app config (JSON-driven routes), and optional authentication screens—all pre-wired to use mEye's JSON-driven widget dispatch and state management (`MiCubit`, `MiFactory`, etc.). It is **not** part of the runtime app; it is a separate code-generation concern.

## Conventions

### 1. Template Variants (Auth vs No-Auth)

Templates are split into two variants in `lib/src/generator/templates/`:
- **auth_templates.dart:** Auth-enabled apps (login page, AuthRepository, sign-out, auth-protected routes)
- **no_auth_templates.dart:** Simple apps without user accounts (only MyAPIRepository and MyUserRepository)
- **shared_templates.dart:** Files common to both (theme, app_config.json, scripts)

Variant selection happens in `CreateAppCommand.run()` based on the `--auth` flag (interactive prompt if interactive mode, default false).

### 2. Template Engine & Variable Substitution

**TemplateEngine.render()** does simple `{{varName}}` → string substitution. Template strings are **raw Dart multi-line strings** (r"""...""") containing literal template placeholders:
- `{{projectPackageName}}` — the new app's package name (e.g. "my_app")
- `{{corePackageName}}` — the core package name (read from pubspec.yaml: "meye")
- `{{coreDependencyYaml}}` — dependency spec: `^X.Y.Z` (version), `path: /path/to/meye` (git checkout), or path override
- `{{appServiceKey}}` — underscores stripped from package name (used in app_config payloads)

All writes go through `TemplateEngine.writeFile()`, which renders then creates directories and writes to disk.

### 3. PubSpec Patching

**PubspecPatcher** modifies the generated app's pubspec.yaml to inject core dependencies:
- Adds `meye:` dependency with the resolved spec (version or path)
- Adds `go_router`, `flutter_bloc`, `dio` (required by mEye framework)
- **Propagates dependency_overrides** from core's pubspec.yaml to ensure pinned transitive deps match core's expectations

Call: `PubspecPatcher.patchGeneratedAppPubspec()` after `flutter create` but before `flutter pub get`.

### 4. AppConfigGenerator

**AppConfigGenerator** discovers and validates route JSON files under `app_config/routes/` and outputs:
- **app_config/generated/app_config.json:** Unified config with all discovered routes, ordered by `data.routesOrder` (from app_config.json) then alphabetically (non-wildcard routes first, then wildcard routes)
- **app_config/generated/app_config.g.dart:** Inline Dart string (`app_configPageJson`) with the JSON, used by main.dart

Conventions:
- Route files live at `app_config/routes/<path>/page.json`; path `[param]` syntax becomes `:param` route segments
- page.json contains `{"page": {...}, ...metadata...}` — metadata fields are merged into the page's `metadata` object in generated config
- Wildcards (routes containing `/:` or starting with `:`) sort last for GoRouter precedence

### 5. Flutter Create & Platform Configuration

The tool invokes `flutter create --no-pub` then patches the generated files:
- **Android MinSDK:** Derives maximum minSdk from plugin dependencies (AndroidManifest.xml / build.gradle), patches app/build.gradle{,.kts}
- **Android NDK:** Detects Flutter's pinned NDK version; verifies installation or prompts fix; patches gradle to pin available version
- **Android Desugaring:** Adds coreLibraryDesugaring dependency & flag (required by some plugins)
- **iOS Deployment Target:** Derives max deployment target from plugin podspecs; patches Podfile and IPHONEOS_DEPLOYMENT_TARGET

All preflight checks run **before** flutter create. Post-create patching runs after.

### 6. Entry Point & Argument Parsing

**CreateAppCommand.run()** is the main entry point. Flags:
- `--name` — package name (interactive prompt if omitted)
- `--out` — output directory (default: `<cwd>/<name>`)
- `--org` — reverse-domain org identifier (default: com.example; required)
- `--auth` — include auth scaffolding (boolean flag; default false)
- `--platforms` — comma-separated list for flutter create (e.g. "android,ios"; default: all)
- `--local <path>` — use local path override instead of version (for dev)
- `--android-min-sdk <number>` — force Android minSdk (overrides plugin detection)
- `--no-interactive` — skip prompts, use defaults/flags only

Validation:
- Package name: lowercase letters/numbers/underscores, starts with letter, not a Dart reserved word
- Organization: reverse domain notation (e.g., com.example.app)
- Output dir: must not exist

### 7. File Outputs & Order of Operations

Sequence in `CreateAppCommand.run()`:
1. Parse args, prompt for config (interactive)
2. Find mEye package root (from MEYE_PACKAGE_ROOT env, package_config.json walk, or pubspec walk)
3. Android preflight (NDK check, SDK check)
4. `flutter create --no-pub`
5. Android post-create repairs (NDK pin, desugaring)
6. PubSpec patch
7. Write shared files (theme, app_config/, scripts/)
8. Write auth or no-auth files (main.dart, app.dart, router, repositories, optional login page)
9. Remove default test (test/widget_test.dart)
10. AppConfigGenerator.generate()
11. `flutter pub get`
12. `flutter pub upgrade` (non-fatal if fails)
13. Configure iOS deployment target
14. Sync Android minSdk post-pub (plugins now resolved)

### 8. Gotchas & Edge Cases

- **Package root resolution:** Looks in MEYE_PACKAGE_ROOT env, then package_config.json (supports global pub run), then pubspec walk (git checkout). Fallback order matters for both snapshot distribution and local dev.
- **Flutter create isolation:** Runs with `--no-pub` to allow pubspec patch before dependency resolution (plugin-driven platform config needs this order).
- **Android NDK:** Broken NDK dirs (incomplete downloads) cause Gradle to fail with [CXX1101]. Preflight checks existence and source.properties; post-create repair pins the latest installed version to avoid floating references.
- **iOS**: Deployment target must match or exceed all plugin requirements; Podfile may have platform line commented out (Flutter default); code patches both uncommented and commented lines.
- **Overrides propagation:** If core has dependency_overrides, they are copied to the generated app to prevent version skew on transitive deps.

## Cross-Links

- Reference doc: `documentation/generator.md`
- Generator files: `bin/create_app.dart`, `lib/src/generator/*.dart`, `lib/src/generator/templates/*.dart`
- mEye runtime: `lib/src/core/` (MiCubit, MiFactory, MiProcessor)
- Generated app structure: main.dart + app.dart + router + app_config/ + repositories/
