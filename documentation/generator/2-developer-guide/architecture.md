# Architecture

← [Developer guide](README.md) · [Documentation hub](../README.md)

How the generator works under the hood.

---

## Entry point

**File:** `bin/create_app.dart`

Simple wrapper that instantiates `CreateAppCommand` and runs it with stdio.

---

## CreateAppCommand lifecycle

**File:** `lib/src/generator/create_app_command.dart`

Orchestrates the full workflow:

1. **Parse args** — Extract flags (--name, --out, --org, --auth, --platforms, --android-min-sdk, --no-interactive, --local).
2. **Locate mEye core** — Search for package root via MEYE_PACKAGE_ROOT env, package_config.json, or walk up parent directories (max 10 levels).
3. **Read core pubspec** — Extract name and version from the found package.
4. **Resolve core dependency** — Determine if mEye will be a version spec or path override (based on --local flag).
5. **Prompt user** (interactive mode only) — Ask for project name, output dir, organization, auth preference.
6. **Validate inputs** — Check package name (lowercase, no reserved words), organization (reverse domain).
7. **Preflight checks** — Verify Android SDK/NDK and iOS tools are installed.
8. **Run flutter create** — Shell out to `flutter create --org <org> --platforms <platforms> <out>/<name>`.
9. **Patch pubspec** — Inject mEye core, go_router, flutter_bloc, dio; propagate core's dependency_overrides.
10. **Write templates** — Render and write main.dart, app.dart, router, theme, repositories, app_config skeleton.
11. **Write auth templates** (if --auth) — Render and write LoginPage, LoginCubit, MyAuthRepository.
12. **Generate app config** — Call AppConfigGenerator to merge discovered page.json files.
13. **Run pub get/upgrade** — Fetch dependencies.
14. **Post-config platforms** — Patch Android build.gradle (minSdk, core library desugaring), patch iOS Podfile and build settings.

---

## TemplateEngine

**File:** `lib/src/generator/template_engine.dart`

Simple variable substitution:

```dart
render(template, {"projectPackageName": "my_app"})
  // Replaces {{projectPackageName}} with my_app in the template string
```

`writeFile()` combines rendering + file creation + directory recursion.

---

## Template sets

Three groups of raw Dart string templates:

### AuthTemplates
**File:** `lib/src/generator/templates/auth_templates.dart`

- `loginPageTemplate` — A JSON-driven login screen (if --auth).
- `loginCubitTemplate` — LoginCubit state management.
- `myAuthRepositoryTemplate` — Auth repository stub.

### NoAuthTemplates
**File:** `lib/src/generator/templates/no_auth_templates.dart`

- `mainDartTemplate` — main.dart entry point.
- `appDartTemplate` — MaterialApp and theme injection.
- `routerDartTemplate` — GoRouter config.

### SharedTemplates
**File:** `lib/src/generator/templates/shared_templates.dart`

- `themeTemplate` — MyTheme class extending ITheme.
- `appConfigJsonTemplate` — app_config.json skeleton.
- `homePageJsonTemplate` — Starter home page.json.
- Python utility scripts for app_config validation (optional).

---

## AppConfigGenerator

**File:** `lib/src/generator/app_config_generator.dart`

Discovers and merges route JSON:

1. **Recursively scan** `app_config/routes/` for all `page.json` files.
2. **Parse each** — Extract `page` object and any page-level metadata.
3. **Merge metadata** — Page-level fields (outside the `page` key) merge into the `page`'s `metadata` object.
4. **Convert filesystem paths to routes** — Bracket syntax `[param]` → `:param` in route segments.
5. **Sort routes** — Respect `data.routesOrder` list, then alphabetical, then wildcard routes last (GoRouter precedence).
6. **Output** — Write merged `app_config/generated/app_config.json` and `app_config/generated/app_config.g.dart` (inline JSON string).

**Key methods:**
- `_discoverRoutes()` — Recursive walk + parse.
- `_buildOrderedRoutes()` — Sort logic.
- `_fsPathToRoutePath()` — Filesystem path → route path conversion.

---

## PubspecPatcher

**File:** `lib/src/generator/pubspec_patcher.dart`

Injects mEye and required dependencies:

1. **Locate dependencies:** block in pubspec.yaml.
2. **Insert** mEye core, go_router, flutter_bloc, dio at the top of dependencies.
3. **Extract and propagate** the core's `dependency_overrides:` block to the generated app (prevents transitive version drift).

Checks if core is already present to avoid duplicates.

---

## Platform configuration

**Android (in CreateAppCommand):**

1. **Preflight** — Detect minSdk from plugins' AndroidManifest.xml; verify NDK installation.
2. **Post-create** — Patch build.gradle/kts to set minSdk; add core library desugaring flag.

**iOS (in CreateAppCommand):**

1. **Derive** deployment target from plugin podspecs.
2. **Patch Podfile** — Update platform line (handles both commented and active).
3. **Patch build settings** — Set IPHONEOS_DEPLOYMENT_TARGET in xcconfig.

---

## Error handling

- **Package root not found** → Exit with code 2.
- **Invalid project name** (reserved word, invalid chars) → Reject with message.
- **Invalid organization** (not reverse domain) → Reject with message.
- **NDK not installed** → Preflight fails, user prompted to install.
- **Output directory exists** → flutter create will fail; user must specify new directory.
- **pubspec.yaml parse error** → Exit with code 2.

No silent failures; all errors are logged to stderr.
