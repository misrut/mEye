# Getting started

← [Developer guide](README.md) · [Documentation hub](../README.md)

How to actually run the generator.

---

## Prerequisites

- **Flutter** >=3.41 (and Dart >=3.11).
- **Android SDK** (if targeting Android) — minSdk will be derived from plugins.
- **Xcode & CocoaPods** (if targeting iOS).
- **mEye checkout** — The generator lives in the mEye package.

---

## Interactive mode (default)

```bash
cd /path/to/meye/checkout
dart run meye:create_app
```

You will be prompted for:
1. **Project name** — Dart package name (lowercase, no reserved words).
2. **Output directory** — Where to create the app folder (default: cwd/name).
3. **Organization** — Reverse domain (e.g., com.mycompany).
4. **Include auth?** — Yes/no for login scaffolding.

Then the generator runs; check the output for any errors.

---

## Non-interactive mode (CI/CD)

```bash
dart run meye:create_app \
  --name my_app \
  --out /tmp/my_app \
  --org com.example \
  --auth \
  --no-interactive
```

All settings come from flags; no prompts. Useful in CI pipelines.

---

## Local mEye checkout (development)

If you're modifying the generator itself:

```bash
dart run meye:create_app \
  --name my_app \
  --org com.example \
  --local /path/to/meye/checkout
```

The generated app will reference the local mEye path instead of a published version.

---

## Force Android minSdk

```bash
dart run meye:create_app \
  --name my_app \
  --org com.example \
  --android-min-sdk 24
```

Overrides the auto-detected minSdk. Useful if your plugins don't declare their requirements correctly.

---

## Platform-specific builds

```bash
dart run meye:create_app \
  --name my_app \
  --org com.example \
  --platforms ios,android
```

Pass `--platforms` as a comma-separated list. Default is all platforms (ios, android, web, etc.).

---

## Check output

After generation completes:

1. Navigate to the output directory: `cd /path/to/my_app`
2. Verify the structure matches the [scaffolded structure](../1-functional-guide/what-is-the-generator.md#output-structure).
3. Run `flutter pub get` manually if the generator didn't (check for errors).
4. Run `flutter run` to test the app:
   ```bash
   cd /path/to/my_app
   flutter run
   ```

The app should launch with a welcome message and a drawer menu.

---

## Troubleshooting

**"Could not locate package root"**
- The generator couldn't find mEye's pubspec.yaml.
- Set `MEYE_PACKAGE_ROOT` env var, or run from within the mEye checkout.

**"Invalid project name"**
- Check that your name is lowercase, starts with a letter, uses only a-z, 0-9, _.
- Avoid Dart reserved words (class, if, var, etc.).

**"NDK not found" (Android)**
- Run `flutter doctor` to see what's missing.
- Install the NDK version Flutter requires (typically in Android Studio SDK Manager).

**"Output directory already exists"**
- Choose a new directory or delete the existing one first.

**Pub resolution errors after generation**
- Run `flutter pub upgrade` in the generated app.
- Check that mEye's dependency_overrides are present in pubspec.yaml.

---

## Next steps after generation

1. Open the app in your IDE (VS Code, Android Studio, etc.).
2. Familiarize yourself with the scaffolded structure.
3. Start adding pages: create `app_config/routes/<name>/page.json` files.
4. Customize repositories in `lib/repositories/`.
5. Update theme colors and styles in `lib/theme/theme.dart`.
6. Implement auth logic in `lib/repositories/MyAuthRepository.dart` (if --auth).
7. Read [mEye's own documentation](../../documentation/) for framework concepts.
