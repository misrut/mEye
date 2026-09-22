# MiRouter Architecture

## Core Class

**MiRouter** (`lib/src/features/navigation/router/MiRouter.dart`)

Manages GoRouter config and provides extension hooks. Key properties/methods:

- `initialRoute` (getter) — starting path (default: "/home"); override to customize
- `authRedirect(context, appState, routerState, pageConfig)` — auth gate callback
  - Returns null to allow, or a redirect path (string) to silently navigate
  - Called by MiAuthWrapper before page renders and on auth state changes
  - Default: redirects unauthenticated to "/login", authenticated users away from "/login" to "/home"
- `extraRoutes` (getter) — list of GoRoute for host-specific pages; prepended to route list for priority
- `routeInit(context, state, child)` — hook called once per route change before UI builds (e.g., analytics init)
- `wrapperBuilder(context, state, child)` — wrap page child in BLoC/provider layers (e.g., theme, locale cubits)
- `router` (getter) — returns configured GoRouter instance

## GoRouter Setup (appRouter getter)

Builds GoRouter with:
- `initialLocation: initialRoute`
- `navigatorKey: _rootNavigatorKey` (global nav key)
- ShellRoute wrapping all routes; builder injects:
  - `MiAppWrapper` (top-level loading/error)
  - `MiAuthWrapper` (if auth repo exists) with `authRedirect` callback
  - `wrapperBuilder()` result (host-specific providers)
- Catch-all routes (4-level deep):
  - `/:route1`, `/:route1/:route2`, `/:route1/:route2/:route3`, `/:route1/:route2/:route3/:route4`
  - All merge pathParameters + queryParameters into `pageArgs`; route DefaultPage

## Built-in Routes

- `/mi-select-from-list` — MiSelectFromListPage (utility)
- `/mi-reorder-list` — MiReorderListPage (utility)
- Catch-all routes (1–4 levels deep) → DefaultPage

**Gotcha:** `extraRoutes` must be prepended (not appended) to guarantee priority over catch-alls; routes list is built as `[...extraRoutes, ...builtIn]`
