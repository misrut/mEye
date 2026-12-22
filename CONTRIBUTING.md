# Contributing to mEye

Thanks for helping improve `meye`. This page is the short version; the [Contributing section of the README](README.md#contributing) has the step-by-step PR flow.

## Setup

Use Flutter `>=3.41` and Dart `>=3.11`.

```bash
flutter pub get
flutter analyze
flutter test
```

`flutter test` and `flutter analyze` must pass with no new errors before you open a pull request. Existing analyzer infos and warnings are known; please do not add new ones.

## What belongs in mEye

mEye is a generic, config-driven UI framework. It must stay free of application-specific code:

- **No product or business logic.** Carts, orders, deliveries and similar features belong in a separate package that plugs into mEye through the extension API (`MiExtension`, `MiExtensionRegistry`; see [documentation/core/extension-api.md](documentation/core/extension-api.md)).
- **No hard-coded data keys.** Identity and session keys (user id, token, roles, ...) come from `MiDataKeys`. Add a field there instead of a string literal. The secure-storage keys must keep their defaults, because changing them logs existing users out.
- **No hard-coded hosts, routes or brand names.** Take them from configuration or `MiExtension.settings`.
- `test/no_domain_literals_test.dart` enforces the last two rules; run it before you push.

## Adding or changing a component, action or message type

- Register it in the relevant factory (`MiFactory`, action registry, chat builders) and keep the JSON key stable once released; changing a key breaks existing configs.
- Add a documentation entry under `documentation/` and a test under `test/` (see `test/AGENTS.md` for the test catalogue).
- Document public API with doc comments, avoid `print()` in library code, and follow [Effective Dart](https://dart.dev/effective-dart).
- Add a line to `CHANGELOG.md`. Breaking changes are called out as such.

## Reporting problems

- Bugs and feature requests: open an issue with your Flutter and Dart versions, the platform, and a minimal reproduction.
- Security problems: do not open a public issue; follow [SECURITY.md](SECURITY.md).

By contributing you agree that your contribution is licensed under the [MIT License](LICENSE) and that you will follow the [Code of Conduct](CODE_OF_CONDUCT.md).
