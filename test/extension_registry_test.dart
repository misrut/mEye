import 'package:flutter_test/flutter_test.dart';
import 'package:meye/meye_extend.dart';

class _Hook implements IAppLifecycleHook {
  final String name;

  _Hook(this.name);

  @override
  Future<void> onAuthenticated() async {}

  @override
  void onUnauthenticated() {}
}

void main() {
  tearDown(MiExtensionRegistry.reset);

  test('install merges two extensions: maps unioned, later wins, hooks concatenated', () {
    final h1 = _Hook('first');
    final h2 = _Hook('second');
    final a = MiExtension(
      settings: {'a': '1', 'shared': 'old'},
      lifecycleHooks: [h1],
    );
    final b = MiExtension(
      settings: {'shared': 'new', 'b': '2'},
      lifecycleHooks: [h2],
    );

    MiExtensionRegistry.install([a, b]);

    expect(MiExtensionRegistry.current.settings,
        {'a': '1', 'shared': 'new', 'b': '2'});
    expect(MiExtensionRegistry.current.lifecycleHooks, [h1, h2]);
  });

  test('install is idempotent and does not duplicate lifecycleHooks', () {
    final hook = _Hook('only');
    final ext = MiExtension(lifecycleHooks: [hook]);

    MiExtensionRegistry.install([ext]);
    MiExtensionRegistry.install([ext]);

    expect(MiExtensionRegistry.current.lifecycleHooks, [hook]);
  });

  test('setting() returns null when unset and the value when set', () {
    expect(MiExtensionRegistry.setting('chat.brandSenderName'), isNull);

    MiExtensionRegistry.install([
      const MiExtension(settings: {'chat.brandSenderName': 'Foodla'}),
    ]);

    expect(MiExtensionRegistry.setting('chat.brandSenderName'), 'Foodla');
    expect(MiExtensionRegistry.setting('unknown.key'), isNull);
  });

  test('reset() clears the installed extension', () {
    MiExtensionRegistry.install([
      MiExtension(
        settings: {'chat.imageBaseUrl': 'x'},
        lifecycleHooks: [_Hook('gone')],
      ),
    ]);

    MiExtensionRegistry.reset();

    expect(MiExtensionRegistry.current.settings, isEmpty);
    expect(MiExtensionRegistry.current.lifecycleHooks, isEmpty);
    expect(MiExtensionRegistry.setting('chat.imageBaseUrl'), isNull);
  });
}
