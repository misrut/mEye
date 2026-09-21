# Concepts

← [Functional guide](README.md) · [Documentation hub](../README.md)

Core ideas in the mEye generator.

---

## Scaffolding

The generator **scaffolds** a Flutter app: it creates a working skeleton with all the wiring (dependencies, routing, app structure) already in place. You then fill in your business logic, UI, and data sources.

Think of it as a template engine + project setup tool, not code generation on each build.

---

## Templates

A **template** is a file or code block with placeholder variables like `{{projectPackageName}}`. The generator renders templates by substituting placeholders with real values you provided (app name, organization, etc.).

Example:
```dart
// Template
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

// After rendering (if corePackageName = "meye")
import 'package:meye/meye.dart';
```

Three template groups exist:
- **Auth templates** — login page, auth cubit, auth repository (optional).
- **No-auth templates** — main.dart, app.dart, router, theme (always written).
- **Shared templates** — theme base, app config skeleton, Python utility scripts.

---

## App config

**App config** is the unified JSON file that describes your app's routes, metadata, and data. Pages are defined as individual `page.json` files in `app_config/routes/<path>/`. The generator:

1. Discovers all `page.json` files recursively.
2. Merges them into a single `app_config/generated/app_config.json`.
3. Outputs an inline Dart string in `app_config/generated/app_config.g.dart` for runtime access.

You edit individual `page.json` files; the merged output is auto-generated and should never be committed.

---

## Dependency management

The generator patches `pubspec.yaml` to add:

- **mEye core** — the framework (resolved from local path or version spec).
- **go_router** — routing library (^17.2.0).
- **flutter_bloc** — state management (^9.1.1).
- **dio** — HTTP client (^5.9.0).

It also **propagates** mEye's own `dependency_overrides` block to your app's pubspec, ensuring that transitive dependency versions match the core's expectations.

---

## Platform configuration

The generator derives platform constraints from plugin metadata:

- **Android minSdk** — read from plugins' AndroidManifest.xml files; verified against Flutter's pinned NDK.
- **iOS deployment target** — read from plugin podspecs; patched into Podfile and build config.

This ensures your app's native layers match plugin requirements out of the box.

---

## Variable substitution

These variables are available in all templates:

| Variable | Example | Used for |
|---|---|---|
| `{{projectPackageName}}` | `my_app` | The new app's package name |
| `{{corePackageName}}` | `meye` | mEye's package name |
| `{{coreDependencyYaml}}` | `^3.1.3` or `path: ../meye` | Resolved mEye dependency spec |
| `{{appServiceKey}}` | `myapp` | Package name with underscores stripped (used in service registration) |

---

## Modes

### Interactive mode (default)
Prompts you for each setting (name, output dir, organization, auth). Defaults are shown in brackets.

### Non-interactive mode (`--no-interactive`)
Uses only flags and defaults; no prompts. Used in CI/CD pipelines.

### Local development mode (`--local /path/to/meye`)
Points to a local mEye checkout instead of published versions. Useful when the generator itself or meye is in active development.
