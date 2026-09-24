# Extending

← [Developer guide](README.md) · [Documentation hub](../README.md)

How to add new templates or modify what the generator scaffolds.

---

## Add a new template

### Step 1: Define the template string

Templates live in `lib/src/generator/templates/`. Decide which file to add to:

- **auth_templates.dart** — Auth-related screens/logic.
- **no_auth_templates.dart** — Core app structure (main.dart, router, etc.).
- **shared_templates.dart** — Shared UI, config, utilities.

Add a new static constant string:

```dart
// In shared_templates.dart
static const String myNewTemplate = r"""
import 'package:flutter/material.dart';

class {{projectPackageName}}Service {
  // Your template code here
  // Use {{placeholder}} for variables
}
""";
```

Note the `r"""..."""` syntax (raw string) — this allows literal `{{...}}` without escaping.

### Step 2: Add template variables if needed

Check which variables you need:

- `{{projectPackageName}}` — the app's package name
- `{{corePackageName}}` — mEye's package name (usually "meye")
- `{{coreDependencyYaml}}` — the dependency spec (version or path)
- `{{appServiceKey}}` — package name with underscores stripped

If you need new variables, add them in `CreateAppCommand._buildTemplateVars()` before rendering.

### Step 3: Call the template in CreateAppCommand

In `CreateAppCommand.run()`, after templates are written, render your new template:

```dart
await _templateEngine.writeFile(
  root: appDir,
  relativePath: 'lib/services/my_new_service.dart',
  content: SharedTemplates.myNewTemplate,
  variables: templateVars,
);
```

### Step 4: Test

Run the generator and verify the file is created with correct variable substitution.

---

## Modify an existing template

### Step 1: Locate and edit

Find the template in `lib/src/generator/templates/<file>.dart` and edit the string.

### Step 2: Preserve placeholders

If your change affects a placeholder-heavy section, double-check the syntax:
- Always use `{{varName}}` with double braces.
- Use raw strings (`r"""..."""`) to avoid escaping issues.

### Step 3: Test

Regenerate an app and verify the changes appear in the scaffolded code.

---

## Customize the app structure

### Change output file paths

If you want generated files to go to a different folder:

```dart
// Before:
relativePath: 'lib/repositories/MyAPIRepository.dart'

// After:
relativePath: 'lib/data/repositories/MyAPIRepository.dart'
```

Update the file path when calling `_templateEngine.writeFile()`.

### Change pubspec.yaml patches

Modify `PubspecPatcher._patchText()` to add/remove dependencies:

```dart
final toInsert = <String>[
  '  my_package:',
  '    ^1.0.0',
  '  another_package: ^2.0.0',
  // ... existing entries
];
```

### Change platform configuration

To modify Android or iOS setup, edit `CreateAppCommand` methods:
- `_deriveAndroidMinSdk()` and `_patchAndroidBuildGradle()` for Android.
- `_deriveIosDeploymentTarget()` and `_patchIosPlatformConfig()` for iOS.

---

## Add a conditional template

Currently, templates are **not conditional** — all non-auth templates are always written; auth templates only if `--auth` is passed.

To add a conditional template:

1. **Add a new flag** in `_parseArgs()` (e.g., `--with-analytics`).
2. **Read the flag** in `CreateAppCommand.run()`.
3. **Conditionally write** the template:

```dart
if (flags.containsKey('with-analytics')) {
  await _templateEngine.writeFile(
    root: appDir,
    relativePath: 'lib/services/analytics_service.dart',
    content: SharedTemplates.analyticsTemplate,
    variables: templateVars,
  );
}
```

---

## Regenerate the app config schema

The app config is auto-generated from discovered `page.json` files. To change how routes are merged or sorted:

Edit `AppConfigGenerator._buildOrderedRoutes()` to modify sort logic, or `_fsPathToRoutePath()` to change filesystem-to-route conversion.

---

## Add Python utility scripts

If you want to include additional helper scripts (like the existing app_config.py):

1. Add a template string in `shared_templates.dart`.
2. Write it to `scripts/` in `CreateAppCommand.run()`.
3. Document its usage in the README or in a comments section.

---

## Testing your changes

1. **Unit test** — Add tests in `test/` (if they exist).
2. **Integration test** — Run the generator and inspect the output:
   ```bash
   dart run meye:create_app --name test_app --org com.test --no-interactive
   cd test_app
   flutter pub get
   flutter run
   ```
3. **Clean up** — Delete the generated app after testing.

---

## Breaking changes

If your change fundamentally alters what gets scaffolded (e.g., removing a template, renaming a file):

1. Update the [templates catalog](../3-implementation/templates-catalog.md).
2. Document the change in [deviations-from-plan](../3-implementation/deviations-from-plan.md).
3. Consider a version bump in mEye's pubspec.yaml to signal to users that generated apps may be incompatible.
