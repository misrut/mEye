# Extending MiRouter

Every host app defines its own router by subclassing MiRouter. Common patterns:

## Define Initial Route

```dart
class MyRouter extends MiRouter {
  @override
  String get initialRoute => '/dashboard'; // not /home
}
```

## Add Custom Routes

Override `extraRoutes` to prepend host-specific pages:

```dart
@override
List<GoRoute> get extraRoutes => [
  GoRoute(
    name: 'profile',
    path: '/profile',
    builder: (context, state) => ProfilePage(
      userId: state.pathParameters['userId'],
    ),
  ),
  GoRoute(
    name: 'settings',
    path: '/settings',
    builder: (context, state) => SettingsPage(),
  ),
];
```

Routes are prepended to meye's catch-alls, so `/profile` matches before `/:route1`.

## Custom Auth Logic

Override `authRedirect` to implement app-specific gates:

```dart
@override
String? authRedirect(
  BuildContext context,
  AppState appState,
  GoRouterState routerState,
  Map? pageConfig,
) {
  // Check user role + route
  if (pageConfig?['requireRole'] == 'admin' && appState.userRole != 'admin') {
    return '/forbidden';
  }
  // Default auth logic
  return super.authRedirect(context, appState, routerState, pageConfig);
}
```

## Wrap Routes with Providers

Override `wrapperBuilder` to inject BLoCs, cubits, or theme providers:

```dart
@override
Widget wrapperBuilder(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => CartCubit()),
      BlocProvider(create: (_) => UserCubit()),
    ],
    child: child,
  );
}
```

This wraps every page route with these providers, making them available to descendants.

## Initialize on Route Change

Override `routeInit` for per-route setup (analytics, logging):

```dart
@override
void routeInit(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  Analytics.logPageView(state.matchedLocation);
  // Or init child-specific state
}
```

## Extension Contract

- Overrides are optional; meye provides sensible defaults (no auth, initial="/home", no extra routes, pass-through wrapperBuilder)
- `authRedirect` is called *before* page render AND on every auth state change (via listener in MiAuthWrapper)
- `extraRoutes` list prepends; order matters (first match wins)
- `wrapperBuilder` wraps the entire page tree; useful for theme/locale scoping
- All hooks receive full `GoRouterState` for path params, query params, and matched location
