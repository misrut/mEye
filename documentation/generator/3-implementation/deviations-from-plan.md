# Deviations from plan

← [Implementation](README.md) · [Documentation hub](../README.md)

Real gotchas, TODOs, and discrepancies found in the generator codebase.

---

## Template strings are raw, not parsed

**Issue:** Templates are defined as raw Dart strings (`r"""..."""`), which means no dynamic conditionals. All non-auth files are always written; auth files only if the `--auth` flag is used.

**Impact:** If you want to conditionally include code based on user input (other than `--auth`), you must either:
1. Add a new flag and check it in `CreateAppCommand.run()`.
2. Write placeholder/stub code in the template that users manually edit.

**Workaround:** Currently no templating engine for conditionals (e.g., `{{#if includeAnalytics}}`). Consider adding a proper template processor if this becomes common.

---

## No variable interpolation in nested JSON

**Issue:** Template variables (`{{projectPackageName}}`) are substituted via simple string replacement **after** parsing. If a template contains JSON with placeholders, the JSON is treated as a string, not parsed.

**Example:**
```json
{
  "appName": "{{projectPackageName}}"
}
```
After rendering, this is valid JSON. But if you nest variables in complex JSON structures, you must be careful about quote escaping.

**Impact:** Keep variables in JSON templates simple; avoid complex nesting.

---

## Flutter create output dir requirement

**Issue:** `flutter create <dir>` requires `<dir>` to **not exist**. The generator does not automatically clean up or merge if you re-run with an existing output directory.

**Impact:** Users must choose a new directory or manually delete the old one. Adding a `--force` flag to overwrite is not implemented.

**Workaround:** Document this in usage; consider adding `--force` if users report friction.

---

## Android minSdk detection fragile

**Issue:** minSdk is derived from `AndroidManifest.xml` in plugin .aar files, which are unpacked after `flutter create`. This means:
1. You must run preflight checks **before** `flutter create` (to warn early).
2. You must re-derive and patch **after** `pub get` (when plugins are resolved).

**Current code:** Reads plugin manifests from `.pub-cache` or the `.gradle` cache, which may not be reliable across environments.

**Workaround:** If minSdk derivation fails, users can manually pass `--android-min-sdk X` to override.

**TODO:** Consider using `flutter pub deps` or analyzing pubspec.lock after pub get for more reliable detection.

---

## iOS deployment target detection not automated

**Issue:** iOS deployment target is derived from plugin podspecs, but the code walks the `.pub-cache` directory, which may not be synchronized if a user has `pub get` but no CocoaPods install yet.

**Impact:** iOS patching may set an older target than plugins require, or fail to read podspecs at all.

**Workaround:** Run `pod repo update && pod install` in the generated app after generation.

**TODO:** Consider deferring iOS config patching until after `pub get` and `pod install`.

---

## Pubspec.yaml parsing is line-based

**Issue:** `PubspecPatcher` parses pubspec.yaml by splitting on newlines and looking for `dependencies:` marker. It does not use a full YAML parser.

**Impact:** Unusual formatting (tabs vs. spaces, multi-line strings) may break insertion logic.

**Workaround:** `flutter create` produces standard formatting, so this is rare in practice. If users manually edit pubspec before calling the patcher, they may hit issues.

**Code:** `PubspecPatcher._patchText()` is the fragile function.

---

## No check for existing mEye dependency

**Issue:** If the generated app's pubspec.yaml already has `meye:` in dependencies, `PubspecPatcher` will not duplicate it, but it also does not verify the spec is correct.

**Impact:** Silent failure if `meye:` is already present with wrong version/path.

**Code:**
```dart
final alreadyHasCore = lines.any((l) => l.trim() == '$corePackageName:');
if (alreadyHasCore) return text;
```

**TODO:** Add a warning if `meye:` is found but with a different spec.

---

## Environment variable lookup for package root

**Issue:** Generator looks for mEye package root via:
1. `MEYE_PACKAGE_ROOT` env var.
2. `package_config.json` in .dart_tool.
3. Walk parent directories up to 10 levels.

**Impact:** If mEye is not in a standard location and env var is not set, detection may fail.

**Workaround:** Set `MEYE_PACKAGE_ROOT=/absolute/path/to/meye` before running.

**Code:** `CreateAppCommand._findPackageRoot()`

---

## Auth templates are minimal

**Issue:** LoginPage and LoginCubit are basic scaffolds. Real auth (token handling, persistence, refresh, logout) is stubbed in MyAuthRepository.

**Impact:** Users must implement the actual auth logic; the generated code is a skeleton.

**Documentation:** This is intentional, but not obvious from the templates. Users should read the [developer guide](#) and mEye's framework docs on repositories.

---

## App config generation does not validate JSON

**Issue:** `AppConfigGenerator` discovers `.page.json` files and parses them, but does not validate against a schema.

**Impact:** Invalid JSON in a `page.json` file is silently skipped; no error logged.

**Code:**
```dart
try {
  data = jsonDecode(await ent.readAsString()) as Map<String, dynamic>;
} catch (_) {
  continue;  // Silently skip
}
```

**TODO:** Add a `--strict` mode that warns on parse errors.

---

## Wildcard route sorting is order-dependent

**Issue:** Routes containing `/:` or starting with `:` are sorted last (GoRouter precedence), but the sort order within wildcard routes is alphabetical, which may not match user intent.

**Impact:** If you have multiple param routes, their order in the final config depends on alphabetical sort, not the `routesOrder` list.

**Example:**
```
routesOrder: []  (empty)
discovered: { /home: ..., /user/:id: ..., /product/:id: ... }
sorted: [ /home, /product/:id, /user/:id ]  (alphabetical, not discovered order)
```

**Workaround:** Explicitly list wildcard routes in `app_config.json`'s `data.routesOrder` to control order.

**Code:** `AppConfigGenerator._buildOrderedRoutes()`

---

## Dependency_overrides propagation unconditional

**Issue:** If mEye's pubspec has a `dependency_overrides:` block, it is always propagated to the generated app, even if the user doesn't want it.

**Impact:** Users cannot opt out of overrides; they must manually edit pubspec.yaml after generation if they want to use published versions.

**Workaround:** Manually remove the `dependency_overrides:` block from generated pubspec.yaml if needed.

**TODO:** Consider adding a `--no-overrides` flag.

---

## NDK version check is advisory only

**Issue:** Preflight checks verify that the Flutter-pinned NDK is installed, but do not halt if it's missing. A warning is printed, but generation continues.

**Impact:** If NDK is not installed, Android build may fail later.

**Code:** `CreateAppCommand._checkAndroidNdkInstallation()` — checks and warns, but doesn't return early.

**TODO:** Make NDK check fail-fast if user targets Android.

---

## No rollback on failure

**Issue:** If generation fails partway through (e.g., during `pub get`), the partially-created app is left on disk.

**Impact:** Users must manually clean up or pass a different `--out` directory on retry.

**Workaround:** Document this; suggest using a temp directory for testing.

---

## Python scripts are templates, not executed

**Issue:** `app_config.py` and `watch_app_config.py` are written as template files but are never executed by the generator. They are reference implementations.

**Impact:** Users must manually run `python scripts/app_config.py` to validate; no automatic validation during scaffolding.

**Workaround:** Users can integrate Python scripts into their CI/CD or pre-commit hooks.

---

## Hard-coded version strings for dependencies

**Issue:** Dependency versions (go_router: ^17.2.0, flutter_bloc: ^9.1.1, dio: ^5.9.0) are hard-coded in `PubspecPatcher._patchText()`.

**Impact:** When new versions are released, the generator still injects old versions. Users must manually upgrade or a new mEye release is required.

**Code:**
```dart
'  go_router: ^17.2.0',
'  flutter_bloc: ^9.1.1',
'  dio: ^5.9.0',
```

**TODO:** Consider reading dependency versions from mEye's own pubspec, or from a config file.
