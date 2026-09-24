# What is the generator?

← [Functional guide](README.md) · [Documentation hub](../README.md)

The mEye generator is a **scaffolding tool** that creates a new Flutter app pre-configured with mEye's JSON-driven routing, theming, and app config system. It runs once when you bootstrap a host application.

---

## Who uses it

You use the generator if you are:

- **Starting a new Flutter app** that will use mEye as its framework.
- **Building a host application** that hosts mEye's JSON-driven pages and actions.
- **New to mEye** and want a working app structure without manually wiring up routing, dependencies, and theme inheritance.

You do **not** use the generator for:

- Modifying an app after it's been generated (manual edits apply to the scaffolded code).
- Adding individual routes or pages (use JSON files in `app_config/routes/` once generated).
- Updating mEye's core library itself (see meye's own documentation).

---

## What it does

Running the generator:

1. **Prompts for configuration** — app name, organization, and whether to include auth scaffolding.
2. **Runs `flutter create`** — creates the base Flutter project.
3. **Patches dependencies** — adds mEye core, go_router, flutter_bloc, dio, and propagates core's dependency overrides to prevent version conflicts.
4. **Injects templates** — writes starter code for main.dart, app.dart, theme, router, and repositories.
5. **Generates app_config** — scans `app_config/routes/` for JSON page definitions and outputs a unified `app_config.json` + generated Dart file.
6. **Configures platforms** — derives and sets Android minSdk and iOS deployment target from plugin requirements.
7. **Runs `pub get`** — fetches all dependencies.

---

## Output structure

After generation, your app has:

```
my_app/
  lib/
    main.dart                 ← Entry point; initializes repositories and theme
    app.dart                  ← MaterialApp wrapper
    router/
      router.dart             ← GoRouter configuration
    theme/
      theme.dart              ← Custom ITheme subclass
    app_config/
      app_config.json         ← App metadata and routes order
      routes/
        [path]/
          page.json           ← JSON page definitions (you add these)
      generated/
        app_config.json       ← Auto-merged config (do not edit)
        app_config.g.dart     ← Inline JSON string (do not edit)
    repositories/
      MyAPIRepository.dart    ← API communication stubs
      MyAuthRepository.dart   ← Auth logic (if --auth)
      MyUserRepository.dart   ← User data stubs
    screens/
      auth/                   ← Auth flows (if --auth)
  pubspec.yaml                ← Patched with mEye and required dependencies
  android/
  ios/                        ← Platform configs updated with derived SDK versions
```

---

## When to use

- **First time setting up** a new mEye host app.
- **CI/CD bootstrapping** apps from a template (use `--no-interactive` flag).
- **Team onboarding** — generator ensures everyone starts with the same structure.

After generation, all changes are manual: edit templates directly, add pages as JSON, customize repositories.
