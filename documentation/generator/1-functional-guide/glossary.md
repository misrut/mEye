# Glossary

← [Functional guide](README.md) · [Documentation hub](../README.md)

---

**App config**  
The unified JSON file (`app_config/generated/app_config.json`) that describes routes, metadata, and app-wide data. Built by discovering and merging individual `page.json` files from `app_config/routes/`.

**Bootstrap**  
To set up a new app from scratch using the generator, creating the folder structure, dependencies, and starter code.

**Core package**  
The mEye library itself (the framework you're building an app on top of). Located at `../../mEye` in a typical monorepo.

**CreateAppCommand**  
The CLI command that runs when you invoke `dart run meye:create_app`. Orchestrates the entire scaffolding workflow.

**Dependency override**  
A version pinning mechanism in pubspec.yaml's `dependency_overrides:` section. Used to ensure all transitive dependencies align with the core's versions.

**Deployment target** (iOS)  
The minimum iOS version your app supports. Derived from plugin podspecs; set in Podfile and build config.

**FEFO**  
First Expiry, First Out — a stock rotation principle (not directly relevant to the generator, but referenced in mEye framework docs).

**GoRouter**  
The Flutter routing library used by mEye for declarative, URL-based navigation.

**Host app**  
The Flutter app you create with the generator—the application that hosts mEye pages and uses the framework.

**Merge**  
The process of combining individual page.json files into a single app_config.json. Respects a routesOrder list and sorts remaining routes alphabetically.

**minSdk** (Android)  
The minimum Android API level your app supports. Derived from plugin AndroidManifest files; verified against Flutter's NDK.

**NDK**  
Native Development Kit (Android). The generator checks that your Flutter installation's pinned NDK version is fully installed before proceeding.

**Package root**  
The directory containing the core package's pubspec.yaml. The generator locates it via MEYE_PACKAGE_ROOT env, package_config.json, or by walking parent directories.

**Page.json**  
A JSON file describing a single page in `app_config/routes/<path>/page.json`. Contains the page widget tree and actions.

**Placeholder**  
A template variable like `{{projectPackageName}}`. Replaced during rendering with the actual value you provided.

**Platform configuration**  
The process of setting native SDK versions (Android minSdk, iOS deployment target) based on what your dependencies require.

**Pubspec**  
The pubspec.yaml file that declares a Dart/Flutter package's dependencies, metadata, and build configuration.

**Scaffold / Scaffolding**  
Creating a boilerplate app structure with all the plumbing (routing, theming, dependency wiring) ready to go.

**Template**  
A code file or block with placeholders (e.g., theme.dart, main.dart templates) that the generator renders by substituting variables.

**TemplateEngine**  
The class that handles variable substitution in templates (simple string replacement of `{{key}}` → value).

**Transitive dependency**  
A dependency of a dependency. For example, if mEye depends on get_it, and your app depends on mEye, then get_it is a transitive dependency of your app. The generator propagates core's overrides to lock transitive versions.
