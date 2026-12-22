# meye_example

A minimal host app for the [`meye`](../README.md) package, generated with `dart run meye:create_app` (no-auth variant).

It shows the pieces every host app provides: the repositories passed to `AppRepository`, an `AppBloc` that gates rendering, a `MiRouter` subclass, an `ITheme`, and the JSON screen configuration under `lib/app_config/`.

## Run it

```bash
cd example
flutter pub get
flutter run -d chrome
```

The generated API repository points at `http://localhost:8000`; change the base URLs in `lib/main.dart` to your own backend. Screens are described in JSON under `lib/app_config/routes/`; after editing them run `python scripts/app_config.py merge` to regenerate `lib/app_config/generated/`.

## Other platforms

This example ships with `ios` and `web`. To scaffold a fully wired app for other platforms (including Android NDK and minSdk patching), run `dart run meye:create_app` from your own project; see [docs/create_app.md](../docs/create_app.md).
