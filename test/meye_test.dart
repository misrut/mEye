import 'package:flutter_test/flutter_test.dart';
import 'package:meye/meye.dart';
import 'package:meye/meye_extend.dart';

/// Smoke test for the public entry points: both barrels must load together
/// and a fresh install must have no extension registered.
void main() {
  setUp(MiExtensionRegistry.reset);

  test('both public barrels load and MiDataKeys has defaults', () {
    expect(MiDataKeys.defaults.userId, isNotEmpty);
    expect(MiDataKeys.defaults.tokenStorageKey, isNotEmpty);
  });

  test('with no extension installed the registry is empty', () {
    final current = MiExtensionRegistry.current;
    expect(current.actions, isEmpty);
    expect(current.builders, isEmpty);
    expect(current.pageLayouts, isEmpty);
    expect(current.cubits, isEmpty);
    expect(current.lifecycleHooks, isEmpty);
    expect(MiExtensionRegistry.setting('chat.brandSenderName'), isNull);
  });
}
