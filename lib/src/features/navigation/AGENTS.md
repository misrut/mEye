# Navigation Feature (High Impact)

Load when: editing MiRouter (lib/src/features/navigation/MiRouter.dart) — the base class every host app's own router extends.

Router pattern and hooks for app-level navigation, auth gating, and per-route setup. **Changes here affect EVERY host app that extends MiRouter — requires careful backward-compatibility thinking.**

## Conventions

**Overridable hooks in MiRouter (verify exact names in source or documentation/features/misc-ui.md):**
- `initialRoute` (getter): starting route (default: "/home")
- `authRedirect(context, appState, routerState, pageConfig)`: gate access based on auth; return redirect path or null to allow
- `extraRoutes` (getter): list of GoRoute to inject into shell
- `routeInit(context, state, child)`: hook called before UI builds on route change
- `wrapperBuilder(context, state, child)`: wrap route in custom provider/bloc layers (theme, locale, etc.)

**Internal structure:** uses GoRouter with ShellRoute, auto-injects MiAppWrapper and MiAuthWrapper, supports 4-level catch-all routes (`/:route1/:route2/:route3/:route4` → DefaultPage with params merged into pageArgs).

**Gotcha:** authRedirect checked *before* page render; null means allow; return path redirects silently; extraRoutes must prepend to routes list for priority.

## Reference docs

documentation/features/misc-ui.md — full specs, routing flow, and auth-wrapper details.
