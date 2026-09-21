# Navigation Overview

## What It Does

MiRouter is the app's single router factory. It defines initial route, auth gates (redirect unauthenticated users to login), extra routes (host-specific pages), and wrapper layers (BLoC providers, theme, locale). At runtime, MiRouter builds GoRouter with ShellRoute, auto-injects MiAppWrapper + MiAuthWrapper, and falls back to DefaultPage for catch-all routes.

## Why It's Isolated

Routing is platform-specific (mobile vs. web differ), but contracts remain constant. MiRouter's abstract getters + hooks give host apps a clean extension point without forking meye code. Extra routes prepend to meye's built-in stack, ensuring priority. Auth redirect is evaluated before page render—one place to gate access.

## Real Usage

Host app creates `class MyRouter extends MiRouter { @override String get initialRoute => "/home"; @override List<GoRoute> get extraRoutes => [...]; }` and passes `MyRouter().router` to GoRouter at app root. On navigation, MiRouter checks auth, wraps child in providers, and renders page.
