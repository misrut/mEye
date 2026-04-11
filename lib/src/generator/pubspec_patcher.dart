import 'dart:io';

class PubspecPatcher {
  static Future<void> patchGeneratedAppPubspec({
    required String pubspecPath,
    required String corePackageName,
    required String coreDependencyYaml,
    required bool includeAuth,
    required String corePubspecPath,
  }) async {
    final file = File(pubspecPath);
    final original = await file.readAsString();

    final coreOverrides = _extractDependencyOverridesBlock(
      await File(corePubspecPath).readAsString(),
    );

    final updated = _patchText(
      original,
      corePackageName: corePackageName,
      coreDependencyYaml: coreDependencyYaml,
      includeAuth: includeAuth,
      coreOverrides: coreOverrides,
    );
    if (updated != original) {
      await file.writeAsString(updated);
    }
  }

  static String _patchText(
    String text, {
    required String corePackageName,
    required String coreDependencyYaml,
    required bool includeAuth,
    required String? coreOverrides,
  }) {
    final lines = text.split('\n');
    final depIndex = lines.indexWhere((l) => l.trimRight() == 'dependencies:');
    if (depIndex == -1) return text;

    final insertionIndex = _findDependenciesBlockInsertionIndex(lines, depIndex);
    final toInsert = <String>[
      '  $corePackageName:',
      '    $coreDependencyYaml',
      '  go_router: ^17.2.0',
      '  flutter_bloc: ^9.1.1',
      '  dio: ^5.9.0',
      '',
    ];

    final alreadyHasCore = lines.any((l) => l.trim() == '$corePackageName:');
    if (alreadyHasCore) return text;

    lines.insertAll(insertionIndex, toInsert);
    _ensureDependencyOverrides(lines, coreOverrides);
    return lines.join('\n');
  }

  static int _findDependenciesBlockInsertionIndex(List<String> lines, int depIndex) {
    for (var i = depIndex + 1; i < lines.length; i++) {
      final line = lines[i];
      if (!line.startsWith(' ')) return i;
      if (line.trim().isEmpty) continue;
      if (!line.startsWith('  ')) return i;
    }
    return lines.length;
  }

  /// Propagates the core package's dependency_overrides to the generated app.
  static void _ensureDependencyOverrides(List<String> lines, String? coreOverrides) {
    final hasOverrides = lines.any((l) => l.trimRight() == 'dependency_overrides:');
    if (hasOverrides || coreOverrides == null || coreOverrides.trim().isEmpty) return;

    if (lines.isNotEmpty && lines.last.trim().isNotEmpty) {
      lines.add('');
    }
    lines.addAll(coreOverrides.split('\n'));
    if (lines.last.trim().isNotEmpty) {
      lines.add('');
    }
  }

  /// Extracts the raw text of the dependency_overrides: block from a pubspec.yaml string.
  static String? _extractDependencyOverridesBlock(String pubspecText) {
    final lines = pubspecText.split('\n');
    final startIdx = lines.indexWhere((l) => l.trimRight() == 'dependency_overrides:');
    if (startIdx == -1) return null;

    final buf = StringBuffer();
    buf.writeln(lines[startIdx]);

    for (var i = startIdx + 1; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        buf.writeln(line);
        continue;
      }
      // Stop when we hit a new top-level key (no leading whitespace, ends with colon).
      if (!line.startsWith(' ') && line.trimRight().endsWith(':')) break;
      if (!line.startsWith(' ')) break;
      buf.writeln(line);
    }

    final result = buf.toString().trimRight();
    return result.isEmpty ? null : result;
  }
}
