/// Hook an app-level package can register (via [MiExtension.lifecycleHooks])
/// to be notified when the user session starts or ends.
///
/// `AppBloc` calls [onAuthenticated] after a user is authenticated and
/// [onUnauthenticated] when the session is cleared.
abstract class IAppLifecycleHook {
  Future<void> onAuthenticated();

  void onUnauthenticated();
}
