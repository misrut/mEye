import 'package:meye/src/core/extension/MiExtension.dart';

/// Process-wide holder of the installed [MiExtension]s.
///
/// `PageLayout`, `CubitHelper`, the chat `MessageBuilder` and `MapPageLayout`
/// are static and have no `AppRepository` in scope, so they read
/// [current] instead. `AppRepository` calls [install] once at construction.
class MiExtensionRegistry {
  MiExtensionRegistry._();

  /// The merged extension currently installed. Empty until [install] is called.
  static MiExtension current = const MiExtension();

  /// Replaces [current] with the merge of [extensions]. Calling it again
  /// replaces (never accumulates), so repeated installs are idempotent.
  static void install(List<MiExtension> extensions) {
    current = extensions.fold<MiExtension>(
      const MiExtension(),
      (merged, e) => merged.merge(e),
    );
  }

  /// Reads a string setting from the installed extensions, or null if unset.
  static String? setting(String key) => current.settings[key];

  /// Test helper: resets to an empty extension.
  static void reset() => current = const MiExtension();
}
