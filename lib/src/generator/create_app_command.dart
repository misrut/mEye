import 'dart:convert';
import 'dart:io';

import 'package:meye/src/generator/app_config_generator.dart';
import 'package:meye/src/generator/pubspec_patcher.dart';
import 'package:meye/src/generator/template_engine.dart';
import 'package:meye/src/generator/templates/auth_templates.dart';
import 'package:meye/src/generator/templates/no_auth_templates.dart';
import 'package:meye/src/generator/templates/shared_templates.dart';
import 'package:path/path.dart' as p;

const _dartReservedWords = <String>{
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'break', 'case',
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'deferred',
  'do', 'dynamic', 'else', 'enum', 'export', 'extends', 'extension',
  'external', 'factory', 'false', 'final', 'finally', 'for', 'function',
  'get', 'hide', 'if', 'implements', 'import', 'in', 'interface', 'is',
  'late', 'library', 'mixin', 'new', 'null', 'of', 'on', 'operator', 'part',
  'required', 'rethrow', 'return', 'sealed', 'set', 'show', 'static',
  'super', 'switch', 'sync', 'this', 'throw', 'true', 'try', 'type',
  'typedef', 'var', 'void', 'when', 'while', 'with', 'yield',
};

const _maxParentSearchDepth = 10;

class CreateAppCommand {
  Future<int> run(
    List<String> args, {
    required IOSink stdout,
    required IOSink stderr,
    required Stdin stdin,
  }) async {
    final flags = _parseArgs(args);
    final isInteractive = !(flags.containsKey('no-interactive'));
    final androidMinSdkOverride = _parseOptionalInt(flags['android-min-sdk']);

    final packageRoot = _findPackageRoot();
    if (packageRoot == null) {
      stderr.writeln('Error: could not locate package root (pubspec.yaml).');
      return 2;
    }

    final corePubspec = await _readPubspecYaml(p.join(packageRoot, 'pubspec.yaml'));
    if (corePubspec == null) {
      stderr.writeln('Error: failed to parse name/version from pubspec.yaml.');
      return 2;
    }
    final corePackageName = corePubspec.name;
    final coreVersion = corePubspec.version;

    final localOverride = flags['local'] as String?;
    final coreDependencyYaml = _resolveCoreDependencyYaml(
      packageRoot: packageRoot,
      coreVersion: coreVersion,
      localOverride: localOverride,
    );

    if (isInteractive) {
      stdout.writeln('');
      stdout.writeln('╔══════════════════════════════════════════════════════════╗');
      stdout.writeln('║           Flutter App Generator (powered by meye)        ║');
      stdout.writeln('╠══════════════════════════════════════════════════════════╣');
      stdout.writeln('║  This tool creates a new Flutter app pre-configured     ║');
      stdout.writeln('║  with theming, routing, and app config from the meye    ║');
      stdout.writeln('║  core package.                                          ║');
      stdout.writeln('║                                                         ║');
      stdout.writeln('║  Requires Flutter >=3.41 and Dart >=3.11 (meye pubspec).║');
      stdout.writeln('║                                                         ║');
      stdout.writeln('║  You will be asked a few questions to set up your app.  ║');
      stdout.writeln('║  Default values are shown in [brackets] — press Enter   ║');
      stdout.writeln('║  to accept them.                                        ║');
      stdout.writeln('╚══════════════════════════════════════════════════════════╝');
      stdout.writeln('');
    }

    final projectName = isInteractive
        ? _prompt(
            stdin: stdin,
            stdout: stdout,
            label: 'Project name',
            hint: 'A unique Dart package name for your app.\n'
                '  Rules: lowercase letters, numbers, and underscores only.\n'
                '  Must start with a letter. Cannot be a Dart reserved word.\n'
                '  Examples: my_app, todo_tracker, weather_demo',
            defaultValue: null,
            validate: _validatePackageName,
            invalidMessage: 'That name is not valid. Use only lowercase letters (a-z), '
                'numbers (0-9), and underscores (_). It must start with a letter '
                'and cannot be a Dart reserved word (e.g. class, var, if).',
          )
        : (flags['name'] as String?) ?? '';
    if (!_validatePackageName(projectName)) {
      stderr.writeln(
        'Error: invalid project name "$projectName".\n'
        '  Must use only lowercase letters, numbers, and underscores,\n'
        '  start with a letter, and not be a Dart reserved word.\n'
        '  Examples: my_app, todo_tracker, weather_demo',
      );
      return 2;
    }

    final defaultOutputDir = p.join(Directory.current.path, projectName);
    final outputDir = isInteractive
        ? _prompt(
            stdin: stdin,
            stdout: stdout,
            label: 'Output directory',
            hint: 'The folder where your new app will be created.\n'
                '  Can be an absolute path or relative to the current directory.\n'
                '  Tip: press Enter to accept the default.',
            defaultValue: defaultOutputDir,
            validate: (v) {
              final t = v.trim();
              if (t.isEmpty) return false;
              final lower = t.toLowerCase();
              if (lower == 'y' || lower == 'n' || lower == 'yes' || lower == 'no') {
                return false;
              }
              return true;
            },
            invalidMessage: 'Please enter a directory path (or press Enter for the default).',
          )
        : (flags['out'] as String?) ?? defaultOutputDir;

    final org = isInteractive
        ? _prompt(
            stdin: stdin,
            stdout: stdout,
            label: 'Organization identifier',
            hint: 'Your organization in reverse domain notation.\n'
                '  This is used as the app bundle/package ID prefix.\n'
                '  Example: com.mycompany, org.myteam, dev.myname',
            defaultValue: 'com.example',
            validate: _validateOrg,
            invalidMessage: 'Must be in reverse domain notation with at least two parts.\n'
                '  Use only lowercase letters, numbers, and underscores, separated by dots.\n'
                '  Example: com.mycompany, org.myteam',
          )
        : (flags['org'] as String?) ?? 'com.example';
    if (!_validateOrg(org)) {
      stderr.writeln(
        'Error: invalid organization "$org".\n'
        '  Expected reverse domain notation (e.g. com.example, org.myteam).\n'
        '  Use only lowercase letters, numbers, and underscores, separated by dots.',
      );
      return 2;
    }

    final includeAuth = isInteractive
        ? _promptYesNo(
            stdin: stdin,
            stdout: stdout,
            label: 'Include authentication scaffolding?',
            hint: 'If yes, your app will include login/signup screens,\n'
                '  auth state management, and repository stubs for\n'
                '  AuthRepository, UserRepository, and APIRepository.\n'
                '  Choose "n" if your app does not need user accounts.',
            defaultYes: false,
          )
        : (flags.containsKey('auth') ? (flags['auth'] == true) : false);

    final platforms = flags['platforms'] as String?;

    final outputPath = p.normalize(p.absolute(outputDir));
    if (Directory(outputPath).existsSync()) {
      stderr.writeln('Error: output directory already exists: $outputPath');
      return 2;
    }

    if (isInteractive) {
      stdout.writeln('');
      stdout.writeln('── Summary ──────────────────────────────────────────────');
      stdout.writeln('  Project name  : $projectName');
      stdout.writeln('  Output path   : $outputPath');
      stdout.writeln('  Organization  : $org');
      stdout.writeln('  Auth scaffold : ${includeAuth ? "Yes" : "No"}');
      if (platforms != null) {
        stdout.writeln('  Platforms     : $platforms');
      }
      stdout.writeln('─────────────────────────────────────────────────────────');
      stdout.writeln('');
    }

    final androidPreflightExit = _androidNdkPreflight(
      stdout: stdout,
      stderr: stderr,
      platforms: platforms,
    );
    if (androidPreflightExit != 0) return androidPreflightExit;

    stdout.writeln('Creating Flutter app at $outputPath ...');
    final flutterCreateExit = await _flutterCreate(
      stdout: stdout,
      stderr: stderr,
      projectName: projectName,
      outputPath: outputPath,
      org: org,
      platforms: platforms,
    );
    if (flutterCreateExit != 0) return flutterCreateExit;

    await _androidPostCreateNdkRepair(
      outputPath: outputPath,
      stdout: stdout,
      stderr: stderr,
      platforms: platforms,
    );

    await _androidPostCreateDesugaringFix(
      outputPath: outputPath,
      stdout: stdout,
      stderr: stderr,
      platforms: platforms,
    );

    final vars = <String, String>{
      'projectPackageName': projectName,
      'corePackageName': corePackageName,
      'coreDependencyYaml': coreDependencyYaml,
      // Used in get-app-config payloads (e.g. "ieevents"); alphanumeric from package name.
      'appServiceKey': projectName.replaceAll('_', ''),
    };

    final engine = TemplateEngine();

    final pubspecPath = p.join(outputPath, 'pubspec.yaml');
    await PubspecPatcher.patchGeneratedAppPubspec(
      pubspecPath: pubspecPath,
      corePackageName: corePackageName,
      coreDependencyYaml: coreDependencyYaml,
      includeAuth: includeAuth,
      corePubspecPath: p.join(packageRoot, 'pubspec.yaml'),
    );

    await _writeSharedFiles(outputPath: outputPath, engine: engine, vars: vars);
    if (includeAuth) {
      await _writeAuthFiles(outputPath: outputPath, engine: engine, vars: vars);
    } else {
      await _writeNoAuthFiles(outputPath: outputPath, engine: engine, vars: vars);
    }

    await _removeDefaultTests(outputPath);

    await AppConfigGenerator.generate(
      appConfigDir: p.join(outputPath, 'lib', 'app_config'),
    );

    stdout.writeln('Installing dependencies ...');
    final pubGetExit = await _flutterPubGet(
      stdout: stdout,
      stderr: stderr,
      workingDirectory: outputPath,
    );
    if (pubGetExit != 0) return pubGetExit;

    stdout.writeln('Upgrading to latest compatible dependency versions ...');
    final pubUpgradeExit = await _flutterPubUpgrade(
      stdout: stdout,
      stderr: stderr,
      workingDirectory: outputPath,
    );
    if (pubUpgradeExit != 0) {
      stderr.writeln('Warning: flutter pub upgrade failed (non-fatal). Continuing with current versions.');
    }

    // iOS deployment target must be derived *after* plugins are resolved,
    // since `.flutter-plugins-dependencies` is created by `flutter pub get`.
    await _configureIosDeploymentTarget(
      outputPath: outputPath,
      stdout: stdout,
    );

    await _androidPostPubGetMinSdkSync(
      outputPath: outputPath,
      stdout: stdout,
      stderr: stderr,
      platforms: platforms,
      overrideMinSdk: androidMinSdkOverride,
    );

    stdout.writeln('');
    stdout.writeln('✓ Your app "$projectName" is ready!');
    stdout.writeln('');
    stdout.writeln('  Next steps:');
    stdout.writeln('    cd $outputPath');
    stdout.writeln('    flutter run');
    stdout.writeln('');
    return 0;
  }

  Future<void> _androidPostPubGetMinSdkSync({
    required String outputPath,
    required IOSink stdout,
    required IOSink stderr,
    required String? platforms,
    required int? overrideMinSdk,
  }) async {
    if (!_shouldCheckAndroid(platforms)) return;

    final desired = overrideMinSdk ?? _computeAndroidMinSdkFromResolvedPlugins(outputPath);
    if (desired == null) return;

    final appGradleKts = File(p.join(outputPath, 'android', 'app', 'build.gradle.kts'));
    final appGradleGroovy = File(p.join(outputPath, 'android', 'app', 'build.gradle'));

    final isKts = appGradleKts.existsSync();
    final isGroovy = !isKts && appGradleGroovy.existsSync();
    if (!isKts && !isGroovy) return;

    if (isKts) {
      final text = await appGradleKts.readAsString();
      final updated = text
          // Flutter template (kts):
          .replaceAllMapped(
            RegExp(r'^\s*minSdk\s*=\s*flutter\.minSdkVersion\s*$', multiLine: true),
            (_) => '        minSdk = $desired',
          )
          // Some older templates:
          .replaceAllMapped(
            RegExp(r'^\s*minSdk\s*=\s*\d+\s*$', multiLine: true),
            (m) => m.group(0)!.contains('$desired') ? m.group(0)! : '        minSdk = $desired',
          );
      if (updated != text) {
        await appGradleKts.writeAsString(updated);
        stdout.writeln('Android: set minSdk to $desired (derived from resolved plugin requirements).');
      }
      return;
    }

    final text = await appGradleGroovy.readAsString();
    final updated = text
        .replaceAllMapped(
          RegExp(r'^\s*minSdkVersion\s+flutter\.minSdkVersion\s*$', multiLine: true),
          (_) => '        minSdkVersion $desired',
        )
        .replaceAllMapped(
          RegExp(r'^\s*minSdkVersion\s+\d+\s*$', multiLine: true),
          (m) => m.group(0)!.contains('$desired') ? m.group(0)! : '        minSdkVersion $desired',
        );
    if (updated != text) {
      await appGradleGroovy.writeAsString(updated);
      stdout.writeln('Android: set minSdk to $desired (derived from resolved plugin requirements).');
    }
  }

  int? _computeAndroidMinSdkFromResolvedPlugins(String outputPath) {
    final pluginDepsFile = File(p.join(outputPath, '.flutter-plugins-dependencies'));
    if (!pluginDepsFile.existsSync()) return null;

    List<dynamic> androidPlugins;
    try {
      final data = json.decode(pluginDepsFile.readAsStringSync());
      androidPlugins = (data as Map)['plugins']?['android'] as List? ?? [];
    } catch (_) {
      return null;
    }
    if (androidPlugins.isEmpty) return null;

    int? maxMinSdk;
    for (final entry in androidPlugins) {
      final pluginPath = (entry as Map)['path'] as String?;
      if (pluginPath == null || pluginPath.isEmpty) continue;

      final found = _extractMinSdkFromPluginDir(pluginPath);
      if (found == null) continue;
      maxMinSdk = (maxMinSdk == null) ? found : (found > maxMinSdk ? found : maxMinSdk);
    }

    return maxMinSdk;
  }

  int? _extractMinSdkFromPluginDir(String pluginPath) {
    final results = <int>[];

    final manifest = File(p.join(pluginPath, 'android', 'src', 'main', 'AndroidManifest.xml'));
    if (manifest.existsSync()) {
      final v = _parseMinSdkFromManifest(manifest);
      if (v != null) results.add(v);
    }

    final gradle = File(p.join(pluginPath, 'android', 'build.gradle'));
    if (gradle.existsSync()) {
      final v = _parseMinSdkFromGradle(gradle);
      if (v != null) results.add(v);
    }

    final gradleKts = File(p.join(pluginPath, 'android', 'build.gradle.kts'));
    if (gradleKts.existsSync()) {
      final v = _parseMinSdkFromGradle(gradleKts);
      if (v != null) results.add(v);
    }

    if (results.isEmpty) return null;
    return results.reduce((a, b) => a > b ? a : b);
  }

  int? _parseMinSdkFromManifest(File manifest) {
    try {
      final text = manifest.readAsStringSync();
      final m = RegExp(r'android:minSdkVersion\s*=\s*"(\d+)"').firstMatch(text);
      return m == null ? null : int.tryParse(m.group(1)!);
    } catch (_) {
      return null;
    }
  }

  int? _parseMinSdkFromGradle(File gradle) {
    try {
      final text = gradle.readAsStringSync();
      // Covers all known Gradle/Kotlin DSL patterns, including trailing comments:
      //   minSdkVersion 24 // comment
      //   minSdkVersion = 24
      //   minSdk = 24
      //   minSdk 24
      final patterns = <RegExp>[
        RegExp(r'^\s*minSdkVersion\s+(\d+)\b', multiLine: true),
        RegExp(r'^\s*minSdkVersion\s*=\s*(\d+)\b', multiLine: true),
        RegExp(r'^\s*minSdk\s*=\s*(\d+)\b', multiLine: true),
        RegExp(r'^\s*minSdk\s+(\d+)\b', multiLine: true),
      ];
      for (final re in patterns) {
        final m = re.firstMatch(text);
        if (m != null) {
          final v = int.tryParse(m.group(1)!);
          if (v != null) return v;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _androidPostCreateNdkRepair({
    required String outputPath,
    required IOSink stdout,
    required IOSink stderr,
    required String? platforms,
  }) async {
    if (!_shouldCheckAndroid(platforms)) return;

    final appGradleKts = File(p.join(outputPath, 'android', 'app', 'build.gradle.kts'));
    final appGradleGroovy = File(p.join(outputPath, 'android', 'app', 'build.gradle'));

    final isKts = appGradleKts.existsSync();
    final isGroovy = !isKts && appGradleGroovy.existsSync();
    if (!isKts && !isGroovy) return;

    final sdkDir = _findAndroidSdkDir();
    if (sdkDir == null) return;

    final validNdkVersions = _listValidInstalledNdkVersions(sdkDir);
    if (validNdkVersions.isEmpty) return;

    final best = validNdkVersions.last;

    if (isKts) {
      final text = await appGradleKts.readAsString();
      if (!text.contains('ndkVersion')) return;

      final updated = text.replaceAllMapped(
        RegExp(r'^\s*ndkVersion\s*=\s*flutter\.ndkVersion\s*$', multiLine: true),
        (_) => '    ndkVersion = "$best"',
      );
      if (updated != text) {
        await appGradleKts.writeAsString(updated);
        stdout.writeln('Android: pinned NDK version to "$best" (installed) to avoid broken NDK reference.');
      }
      return;
    }

    final text = await appGradleGroovy.readAsString();
    if (!text.contains('ndkVersion')) return;

    final updated = text.replaceAllMapped(
      RegExp(r'^\s*ndkVersion\s+flutter\.ndkVersion\s*$', multiLine: true),
      (_) => '    ndkVersion "$best"',
    ).replaceAllMapped(
      RegExp(r'^\s*ndkVersion\s+"[^"]+"\s*$', multiLine: true),
      (m) => m.group(0)!.contains(best) ? m.group(0)! : '    ndkVersion "$best"',
    );

    if (updated != text) {
      await appGradleGroovy.writeAsString(updated);
      stdout.writeln('Android: pinned NDK version to "$best" (installed) to avoid broken NDK reference.');
    }
  }

  Future<void> _androidPostCreateDesugaringFix({
    required String outputPath,
    required IOSink stdout,
    required IOSink stderr,
    required String? platforms,
  }) async {
    if (!_shouldCheckAndroid(platforms)) return;

    final appGradleKts = File(p.join(outputPath, 'android', 'app', 'build.gradle.kts'));
    final appGradleGroovy = File(p.join(outputPath, 'android', 'app', 'build.gradle'));

    final isKts = appGradleKts.existsSync();
    final isGroovy = !isKts && appGradleGroovy.existsSync();
    if (!isKts && !isGroovy) return;

    const desugarDep = 'com.android.tools:desugar_jdk_libs:2.1.4';

    if (isKts) {
      var text = await appGradleKts.readAsString();
      var changed = false;

      // Enable desugaring in compileOptions.
      if (text.contains('compileOptions')) {
        if (!text.contains('isCoreLibraryDesugaringEnabled')) {
          text = text.replaceFirstMapped(
            RegExp(r'compileOptions\s*\{\s*', multiLine: true),
            (m) => '${m.group(0)}\n        isCoreLibraryDesugaringEnabled = true\n',
          );
          changed = true;
        }
      }

      // Add desugaring dependency.
      if (!text.contains('coreLibraryDesugaring(') && !text.contains('coreLibraryDesugaring("')) {
        if (RegExp(r'^\s*dependencies\s*\{', multiLine: true).hasMatch(text)) {
          text = text.replaceFirstMapped(
            RegExp(r'^\s*dependencies\s*\{\s*', multiLine: true),
            (m) => '${m.group(0)}\n    coreLibraryDesugaring("$desugarDep")\n',
          );
        } else {
          text = '$text\n\ndependencies {\n    coreLibraryDesugaring("$desugarDep")\n}\n';
        }
        changed = true;
      }

      if (changed) {
        await appGradleKts.writeAsString(text);
        stdout.writeln('Android: enabled core library desugaring (required by some plugins like flutter_local_notifications).');
      }
      return;
    }

    var text = await appGradleGroovy.readAsString();
    var changed = false;

    // Enable desugaring in compileOptions.
    if (text.contains('compileOptions')) {
      if (!text.contains('coreLibraryDesugaringEnabled')) {
        text = text.replaceFirstMapped(
          RegExp(r'compileOptions\s*\{\s*', multiLine: true),
          (m) => '${m.group(0)}\n        coreLibraryDesugaringEnabled true\n',
        );
        changed = true;
      }
    }

    // Add desugaring dependency.
    if (!text.contains('coreLibraryDesugaring ')) {
      if (RegExp(r'^\s*dependencies\s*\{', multiLine: true).hasMatch(text)) {
        text = text.replaceFirstMapped(
          RegExp(r'^\s*dependencies\s*\{\s*', multiLine: true),
          (m) => '${m.group(0)}\n    coreLibraryDesugaring \'$desugarDep\'\n',
        );
      } else {
        text = '$text\n\ndependencies {\n    coreLibraryDesugaring \'$desugarDep\'\n}\n';
      }
      changed = true;
    }

    if (changed) {
      await appGradleGroovy.writeAsString(text);
      stdout.writeln('Android: enabled core library desugaring (required by some plugins like flutter_local_notifications).');
    }
  }

  List<String> _listValidInstalledNdkVersions(String sdkDir) {
    final ndkRoot = Directory(p.join(sdkDir, 'ndk'));
    if (!ndkRoot.existsSync()) return const [];

    final versions = <String>[];
    for (final e in ndkRoot.listSync(followLinks: false)) {
      if (e is! Directory) continue;
      final name = p.basename(e.path);
      if (name.startsWith('.')) continue;
      final sourceProps = File(p.join(e.path, 'source.properties'));
      if (!sourceProps.existsSync()) continue;
      if (!_looksLikeVersion(name)) continue;
      versions.add(name);
    }

    versions.sort(_compareVersionStrings);
    return versions;
  }

  bool _looksLikeVersion(String s) => RegExp(r'^\d+(\.\d+)+$').hasMatch(s);

  int _compareVersionStrings(String a, String b) {
    final pa = a.split('.').map(int.parse).toList(growable: false);
    final pb = b.split('.').map(int.parse).toList(growable: false);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  int _androidNdkPreflight({
    required IOSink stdout,
    required IOSink stderr,
    required String? platforms,
  }) {
    if (!_shouldCheckAndroid(platforms)) return 0;

    final sdkDir = _findAndroidSdkDir();
    if (sdkDir == null) {
      stderr.writeln('');
      stderr.writeln('⚠ Android preflight: Android SDK not found.');
      stderr.writeln('  This app includes Android, but I could not locate your Android SDK.');
      stderr.writeln('');
      stderr.writeln('  Fix:');
      stderr.writeln('    - Android Studio → Settings → Android SDK → install an SDK');
      stderr.writeln('    - Then set one of these environment variables:');
      stderr.writeln('        ANDROID_SDK_ROOT=/path/to/Android/sdk');
      stderr.writeln('        ANDROID_HOME=/path/to/Android/sdk');
      stderr.writeln('');
      stderr.writeln('  Tip (macOS default): ~/Library/Android/sdk');
      return 2;
    }

    final requiredNdkVersion = _detectFlutterPinnedNdkVersion(stdout: stdout, stderr: stderr);
    if (requiredNdkVersion == null || requiredNdkVersion.trim().isEmpty) {
      // If we cannot determine the pinned NDK version, don't hard fail. The build
      // will still emit an actionable Gradle error later.
      return 0;
    }

    final sdkManager = _resolveSdkManagerExecutable(sdkDir);
    final requiredNdkDir = Directory(p.join(sdkDir, 'ndk', requiredNdkVersion));
    if (!requiredNdkDir.existsSync()) {
      stderr.writeln('');
      stderr.writeln('✗ Android preflight: Required Android NDK is not installed.');
      stderr.writeln('  Android SDK: $sdkDir');
      stderr.writeln('  Required NDK: $requiredNdkVersion (pinned by your Flutter toolchain)');
      stderr.writeln('  Missing folder: ${requiredNdkDir.path}');
      stderr.writeln('');
      _writeNdkInstallFix(
        stderr: stderr,
        sdkDir: sdkDir,
        sdkManagerPath: sdkManager,
        requiredNdkVersion: requiredNdkVersion,
        removeBrokenNdkDir: null,
      );
      stderr.writeln('');
      stderr.writeln('  Alternatively: Android Studio → SDK Manager → SDK Tools → NDK (Side by side).');
      stderr.writeln('');
      return 2;
    }

    final sourceProps = File(p.join(requiredNdkDir.path, 'source.properties'));
    if (sourceProps.existsSync()) return 0;

    stderr.writeln('');
    stderr.writeln('✗ Android preflight: Broken NDK installation detected.');
    stderr.writeln('  The NDK folder exists but is incomplete (common after a failed or partial download).');
    stderr.writeln('  Android SDK: $sdkDir');
    stderr.writeln('  Required NDK: $requiredNdkVersion (pinned by your Flutter toolchain)');
    stderr.writeln('  Missing file: ${sourceProps.path}');
    stderr.writeln('');
    stderr.writeln('  This commonly causes Gradle failures like:');
    stderr.writeln('    [CXX1101] NDK at ... did not have a source.properties file');
    stderr.writeln('');
    _writeNdkInstallFix(
      stderr: stderr,
      sdkDir: sdkDir,
      sdkManagerPath: sdkManager,
      requiredNdkVersion: requiredNdkVersion,
      removeBrokenNdkDir: requiredNdkDir.path,
    );
    stderr.writeln('');
    stderr.writeln('  Alternatively: Android Studio → SDK Manager → SDK Tools → NDK (Side by side).');
    stderr.writeln('');
    stderr.writeln('  After fixing, re-run:');
    stderr.writeln('    dart run meye:create_app');
    stderr.writeln('');
    return 2;
  }

  /// Resolves [sdkmanager] under [sdkDir] (not usually on PATH).
  String? _resolveSdkManagerExecutable(String sdkDir) {
    String? ifFile(String path) {
      final f = File(path);
      return f.existsSync() ? f.path : null;
    }

    final binName = Platform.isWindows ? 'sdkmanager.bat' : 'sdkmanager';
    final latest = p.join(sdkDir, 'cmdline-tools', 'latest', 'bin', binName);
    final fromLatest = ifFile(latest);
    if (fromLatest != null) return fromLatest;

    final toolsRoot = Directory(p.join(sdkDir, 'cmdline-tools'));
    if (toolsRoot.existsSync()) {
      final dirs = <String>[];
      for (final e in toolsRoot.listSync(followLinks: false)) {
        if (e is! Directory) continue;
        final name = p.basename(e.path);
        if (name == 'latest') continue;
        dirs.add(e.path);
      }
      dirs.sort();
      for (var i = dirs.length - 1; i >= 0; i--) {
        final candidate = p.join(dirs[i], 'bin', binName);
        final hit = ifFile(candidate);
        if (hit != null) return hit;
      }
    }

    final legacy = p.join(sdkDir, 'tools', 'bin', binName);
    return ifFile(legacy);
  }

  void _writeNdkInstallFix({
    required IOSink stderr,
    required String sdkDir,
    required String? sdkManagerPath,
    required String requiredNdkVersion,
    required String? removeBrokenNdkDir,
  }) {
    stderr.writeln('  Fix (copy/paste):');
    if (removeBrokenNdkDir != null) {
      if (Platform.isWindows) {
        stderr.writeln('    rd /s /q ${_shellDoubleQuotedPath(removeBrokenNdkDir)}');
      } else {
        stderr.writeln('    rm -rf ${_shellDoubleQuotedPath(removeBrokenNdkDir)}');
      }
    }
    final pkg = 'ndk;$requiredNdkVersion';
    if (sdkManagerPath != null) {
      stderr.writeln(
        '    ${_shellDoubleQuotedPath(sdkManagerPath)} --install ${_shellDoubleQuotedPath(pkg)}',
      );
    } else {
      stderr.writeln('    sdkmanager --install ${_shellDoubleQuotedPath(pkg)}');
      stderr.writeln('');
      stderr.writeln('  sdkmanager was not found under this SDK. Install "Android SDK Command-line Tools"');
      stderr.writeln('  (Android Studio → SDK Manager → SDK Tools), then run:');
      stderr.writeln(
        '    ${_shellDoubleQuotedPath(p.join(sdkDir, 'cmdline-tools', 'latest', 'bin', Platform.isWindows ? 'sdkmanager.bat' : 'sdkmanager'))} --install ${_shellDoubleQuotedPath(pkg)}',
      );
      stderr.writeln('  (Create that path if your tools live under cmdline-tools/<version>/bin/ instead.)');
    }
  }

  String _shellDoubleQuotedPath(String path) {
    final escaped = path.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '"$escaped"';
  }

  String? _detectFlutterPinnedNdkVersion({
    required IOSink stdout,
    required IOSink stderr,
  }) {
    try {
      final res = Process.runSync(
        'flutter',
        const ['--version', '--machine'],
        runInShell: Platform.isWindows,
      );
      if (res.exitCode != 0) return null;
      final decoded = jsonDecode((res.stdout ?? '').toString());
      if (decoded is! Map) return null;
      final flutterRoot = decoded['flutterRoot']?.toString().trim();
      if (flutterRoot == null || flutterRoot.isEmpty) return null;
      final extPath = p.join(
        flutterRoot,
        'packages',
        'flutter_tools',
        'gradle',
        'src',
        'main',
        'kotlin',
        'FlutterExtension.kt',
      );
      final extFile = File(extPath);
      if (!extFile.existsSync()) return null;
      final text = extFile.readAsStringSync();
      final m = RegExp(r'val\s+ndkVersion:\s*String\s*=\s*"([^"]+)"').firstMatch(text);
      return m?.group(1);
    } catch (_) {
      return null;
    }
  }

  bool _shouldCheckAndroid(String? platforms) {
    if (platforms == null || platforms.trim().isEmpty) return true; // Flutter default includes android.
    final parts = platforms
        .split(',')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
    return parts.contains('android');
  }

  String? _findAndroidSdkDir() {
    final env = Platform.environment;
    final fromEnv = (env['ANDROID_SDK_ROOT'] ?? env['ANDROID_HOME'])?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) {
      final d = Directory(fromEnv);
      if (d.existsSync()) return d.path;
    }

    final home = env['HOME']?.trim();
    if (home != null && home.isNotEmpty) {
      final macDefault = Directory(p.join(home, 'Library', 'Android', 'sdk'));
      if (macDefault.existsSync()) return macDefault.path;

      final linuxDefault = Directory(p.join(home, 'Android', 'Sdk'));
      if (linuxDefault.existsSync()) return linuxDefault.path;
    }
    return null;
  }

  Map<String, Object?> _parseArgs(List<String> args) {
    final out = <String, Object?>{};
    for (var i = 0; i < args.length; i++) {
      final a = args[i];
      if (!a.startsWith('--')) continue;
      final key = a.substring(2);
      if (key == 'no-interactive' || key == 'auth') {
        out[key] = true;
        continue;
      }
      final next = (i + 1) < args.length ? args[i + 1] : null;
      if (next == null || next.startsWith('--')) {
        out[key] = true;
      } else {
        out[key] = next;
        i++;
      }
    }
    return out;
  }

  int? _parseOptionalInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  String _prompt({
    required Stdin stdin,
    required IOSink stdout,
    required String label,
    required String? defaultValue,
    required bool Function(String) validate,
    String? hint,
    String? invalidMessage,
  }) {
    var firstAttempt = true;
    while (true) {
      if (firstAttempt && hint != null) {
        stdout.writeln(hint);
      }
      final suffix = defaultValue == null ? '' : ' [$defaultValue]';
      stdout.write('$label$suffix: ');
      final line = stdin.readLineSync();
      final value = (line == null || line.trim().isEmpty) ? (defaultValue ?? '') : line.trim();
      if (validate(value)) return value;
      stdout.writeln(invalidMessage ?? 'Invalid value. Please try again.');
      firstAttempt = false;
    }
  }

  bool _promptYesNo({
    required Stdin stdin,
    required IOSink stdout,
    required String label,
    required bool defaultYes,
    String? hint,
  }) {
    final def = defaultYes ? 'y' : 'n';
    if (hint != null) {
      stdout.writeln(hint);
    }
    while (true) {
      stdout.write('$label (y/n) [$def]: ');
      final line = stdin.readLineSync();
      final v = (line == null || line.trim().isEmpty) ? def : line.trim().toLowerCase();
      if (v == 'y' || v == 'yes') return true;
      if (v == 'n' || v == 'no') return false;
      stdout.writeln('Please enter "y" for yes or "n" for no.');
    }
  }

  bool _validatePackageName(String v) {
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(v)) return false;
    return !_dartReservedWords.contains(v);
  }

  bool _validateOrg(String v) {
    return RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(v);
  }

  Future<int> _flutterCreate({
    required IOSink stdout,
    required IOSink stderr,
    required String projectName,
    required String outputPath,
    required String org,
    required String? platforms,
  }) async {
    final args = <String>[
      'create',
      outputPath,
      '--no-pub',
      '--org',
      org,
      '--project-name',
      projectName,
    ];
    if (platforms != null && platforms.trim().isNotEmpty) {
      args.addAll(['--platforms', platforms]);
    }
    final res = await Process.run(
      'flutter',
      args,
      runInShell: Platform.isWindows,
    );
    stdout.write(res.stdout);
    stderr.write(res.stderr);
    return res.exitCode;
  }

  Future<int> _flutterPubGet({
    required IOSink stdout,
    required IOSink stderr,
    required String workingDirectory,
  }) async {
    final res = await Process.run(
      'flutter',
      const ['pub', 'get'],
      workingDirectory: workingDirectory,
      runInShell: Platform.isWindows,
    );
    stdout.write(res.stdout);
    stderr.write(res.stderr);
    return res.exitCode;
  }

  Future<int> _flutterPubUpgrade({
    required IOSink stdout,
    required IOSink stderr,
    required String workingDirectory,
  }) async {
    final res = await Process.run(
      'flutter',
      const ['pub', 'upgrade'],
      workingDirectory: workingDirectory,
      runInShell: Platform.isWindows,
    );
    stdout.write(res.stdout);
    stderr.write(res.stderr);
    return res.exitCode;
  }

  Future<void> _configureIosDeploymentTarget({
    required String outputPath,
    required IOSink stdout,
  }) async {
    final podfile = File(p.join(outputPath, 'ios', 'Podfile'));
    if (!podfile.existsSync()) return;

    final desired = _computeIosMinTargetFromResolvedPlugins(outputPath) ?? '12.0';

    var text = await podfile.readAsString();
    var changed = false;

    final uncommentedPlatform = RegExp(
      r"^[ \t]*platform\s+:ios\s*,\s*'[^']+'",
      multiLine: true,
    );
    final commentedPlatform = RegExp(
      r"^[ \t]*#[ \t]*platform\s+:ios\s*,\s*'[^']+'",
      multiLine: true,
    );

    if (uncommentedPlatform.hasMatch(text)) {
      text = text.replaceFirst(
        uncommentedPlatform,
        "platform :ios, '$desired'",
      );
      changed = true;
    } else if (commentedPlatform.hasMatch(text)) {
      // Flutter's default Podfile comments out the platform line. Replace that
      // commented line directly so CocoaPods doesn't auto-assign an older iOS target.
      text = text.replaceFirst(
        commentedPlatform,
        "platform :ios, '$desired'",
      );
      changed = true;
    } else {
      text = "platform :ios, '$desired'\n\n$text";
      changed = true;
    }

    if (!text.contains('IPHONEOS_DEPLOYMENT_TARGET')) {
      final marker = '    flutter_additional_ios_build_settings(target)';
      if (text.contains(marker)) {
        text = text.replaceFirst(
          marker,
          "$marker\n"
          "    target.build_configurations.each do |config|\n"
          "      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '$desired'\n"
          "    end",
        );
        changed = true;
      }
    }

    if (changed) {
      await podfile.writeAsString(text);
      stdout.writeln('Configured iOS deployment target to $desired in ios/Podfile.');
    }
  }

  String? _computeIosMinTargetFromResolvedPlugins(String outputPath) {
    final pluginDepsFile = File(p.join(outputPath, '.flutter-plugins-dependencies'));
    if (!pluginDepsFile.existsSync()) return null;

    List<dynamic> iosPlugins;
    try {
      final data = json.decode(pluginDepsFile.readAsStringSync());
      iosPlugins = (data as Map)['plugins']?['ios'] as List? ?? [];
    } catch (_) {
      return null;
    }
    if (iosPlugins.isEmpty) return null;

    String? maxTarget;
    for (final entry in iosPlugins) {
      final pluginPath = (entry as Map)['path'] as String?;
      if (pluginPath == null || pluginPath.trim().isEmpty) continue;

      final found = _extractIosMinTargetFromPluginDir(pluginPath.trim());
      if (found == null) continue;
      maxTarget = (maxTarget == null) ? found : (_compareVersionStrings(found, maxTarget) > 0 ? found : maxTarget);
    }
    return maxTarget;
  }

  String? _extractIosMinTargetFromPluginDir(String pluginPath) {
    final candidates = <String>[];

    final iosDir = Directory(p.join(pluginPath, 'ios'));
    if (iosDir.existsSync()) {
      for (final ent in iosDir.listSync(followLinks: false)) {
        if (ent is File && ent.path.endsWith('.podspec')) {
          candidates.add(ent.path);
        }
      }
    }

    // Some plugins (esp. federated) place iOS podspecs under darwin/.
    final darwinDir = Directory(p.join(pluginPath, 'darwin'));
    if (darwinDir.existsSync()) {
      for (final ent in darwinDir.listSync(followLinks: false)) {
        if (ent is File && ent.path.endsWith('.podspec')) {
          candidates.add(ent.path);
        }
      }
    }

    String? maxTarget;
    for (final path in candidates) {
      final v = _parseIosDeploymentTargetFromPodspec(File(path));
      if (v == null) continue;
      maxTarget = (maxTarget == null) ? v : (_compareVersionStrings(v, maxTarget) > 0 ? v : maxTarget);
    }
    return maxTarget;
  }

  String? _parseIosDeploymentTargetFromPodspec(File podspec) {
    try {
      final text = podspec.readAsStringSync();
      final patterns = <RegExp>[
        // s.ios.deployment_target = '15.0'
        RegExp(r"ios\.deployment_target\s*=\s*'(\d+(\.\d+)*)'"),
        RegExp(r'ios\.deployment_target\s*=\s*"(\d+(\.\d+)*)"'),
        // s.platform = :ios, '15.0'
        RegExp(r"platform\s*=\s*:ios\s*,\s*'(\d+(\.\d+)*)'"),
        RegExp(r'platform\s*=\s*:ios\s*,\s*"(\d+(\.\d+)*)"'),
        // s.platform     = :ios, 15.0 (rare, but seen in some podspecs)
        RegExp(r'platform\s*=\s*:ios\s*,\s*(\d+(\.\d+)*)'),
      ];
      for (final re in patterns) {
        final m = re.firstMatch(text);
        if (m != null) {
          return m.group(1);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeSharedFiles({
    required String outputPath,
    required TemplateEngine engine,
    required Map<String, String> vars,
  }) async {
    final files = <String, String>{
      p.join('lib', 'theme', 'theme.dart'): SharedTemplates.themeTemplate,
      p.join('lib', 'app_config', 'app_config.json'): SharedTemplates.appConfigJsonTemplate,
      p.join('lib', 'app_config', 'routes', 'home', 'page.json'):
          SharedTemplates.homePageJsonTemplate,
      p.join('scripts', 'app_config.py'): SharedTemplates.appConfigPyScript,
      p.join('scripts', 'watch_app_config.py'): SharedTemplates.watchAppConfigPyScript,
    };
    for (final e in files.entries) {
      await engine.writeFile(
        root: outputPath,
        relativePath: e.key,
        content: e.value,
        variables: vars,
      );
    }
  }

  Future<void> _writeNoAuthFiles({
    required String outputPath,
    required TemplateEngine engine,
    required Map<String, String> vars,
  }) async {
    final files = <String, String>{
      p.join('lib', 'main.dart'): NoAuthTemplates.mainTemplate,
      p.join('lib', 'app.dart'): NoAuthTemplates.appTemplate,
      p.join('lib', 'router', 'router.dart'): NoAuthTemplates.routerTemplate,
      p.join('lib', 'repositories', 'MyAPIRepository.dart'): AuthTemplates.apiRepoTemplate,
      p.join('lib', 'repositories', 'MyUserRepository.dart'): AuthTemplates.userRepoTemplate,
    };
    for (final e in files.entries) {
      await engine.writeFile(
        root: outputPath,
        relativePath: e.key,
        content: e.value,
        variables: vars,
      );
    }
  }

  Future<void> _writeAuthFiles({
    required String outputPath,
    required TemplateEngine engine,
    required Map<String, String> vars,
  }) async {
    final files = <String, String>{
      p.join('lib', 'main.dart'): AuthTemplates.mainTemplate,
      p.join('lib', 'app.dart'): AuthTemplates.appTemplate,
      p.join('lib', 'router', 'router.dart'): AuthTemplates.routerTemplate,
      // Auth variant overrides the shared home page to include a sign-out action.
      p.join('lib', 'app_config', 'routes', 'home', 'page.json'):
          AuthTemplates.homePageJsonTemplate,
      p.join('lib', 'repositories', 'MyAuthRepository.dart'): AuthTemplates.authRepoTemplate,
      p.join('lib', 'repositories', 'MyUserRepository.dart'): AuthTemplates.userRepoTemplate,
      p.join('lib', 'repositories', 'MyAPIRepository.dart'): AuthTemplates.apiRepoTemplate,
      p.join('lib', 'screens', 'auth', 'LoginPage', 'LoginCubit.dart'):
          AuthTemplates.loginCubitTemplate,
      p.join('lib', 'screens', 'auth', 'LoginPage', 'LoginPage.dart'):
          AuthTemplates.loginPageTemplate,
    };
    for (final e in files.entries) {
      await engine.writeFile(
        root: outputPath,
        relativePath: e.key,
        content: e.value,
        variables: vars,
      );
    }
  }

  Future<void> _removeDefaultTests(String outputPath) async {
    final widgetTest = File(p.join(outputPath, 'test', 'widget_test.dart'));
    if (widgetTest.existsSync()) {
      await widgetTest.delete();
    }
  }

  Future<_PubspecInfo?> _readPubspecYaml(String path) async {
    final text = await File(path).readAsString();
    String? name;
    String? version;
    for (final line in const LineSplitter().convert(text)) {
      final trimmed = line.trimRight();
      if (name == null && trimmed.startsWith('name:')) {
        name = trimmed.substring('name:'.length).trim();
      }
      if (version == null && trimmed.startsWith('version:')) {
        version = trimmed.substring('version:'.length).trim();
      }
      if (name != null && version != null) break;
    }
    if (name == null || name.isEmpty || version == null || version.isEmpty) {
      return null;
    }
    return _PubspecInfo(name: name, version: version);
  }

  String? _findPackageRoot() {
    final envRoot = Platform.environment['MEYE_PACKAGE_ROOT']?.trim();
    if (envRoot != null && envRoot.isNotEmpty) {
      final d = Directory(envRoot);
      if (File(p.join(d.path, 'pubspec.yaml')).existsSync()) {
        return p.normalize(d.absolute.path);
      }
    }

    final scriptDir = _directoryContainingPlatformScript();

    // Prefer package_config.json: works for `dart pub global run` / `create_app`
    // (snapshot lives under global_packages/meye/bin/ with no pubspec.yaml there)
    // and for `dart run meye:create_app` from any host project cwd.
    for (final start in [Directory.current, scriptDir]) {
      final resolved = _findMeyeRootByWalkingPackageConfigs(start);
      if (resolved != null) return resolved;
    }

    // Fallback: walk from script for a directory whose pubspec name is meye (git checkout).
    return _findMeyeRootLegacyPubspecWalk(scriptDir);
  }

  Directory _directoryContainingPlatformScript() {
    final scriptPath = p.fromUri(Platform.script);
    if (FileSystemEntity.isFileSync(scriptPath)) {
      return Directory(p.normalize(p.absolute(p.dirname(scriptPath))));
    }
    return Directory(p.normalize(p.absolute(scriptPath)));
  }

  String? _findMeyeRootByWalkingPackageConfigs(Directory start) {
    var dir = Directory(p.normalize(p.absolute(start.path)));
    for (var depth = 0; depth < _maxParentSearchDepth; depth++) {
      final configFile = File(p.join(dir.path, '.dart_tool', 'package_config.json'));
      final root = _meyeRootFromPackageConfigFile(configFile);
      if (root != null) return root;

      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
    return null;
  }

  String? _meyeRootFromPackageConfigFile(File configFile) {
    if (!configFile.existsSync()) return null;
    try {
      final map = jsonDecode(configFile.readAsStringSync()) as Map<String, Object?>;
      final packages = map['packages'] as List?;
      if (packages == null) return null;
      for (final pkg in packages) {
        if (pkg is! Map) continue;
        if (pkg['name'] != 'meye') continue;
        final rootUriStr = pkg['rootUri'] as String?;
        if (rootUriStr == null || rootUriStr.isEmpty) return null;
        final rootPath = _packageConfigRootPath(rootUriStr, configFile.parent.path);
        if (rootPath == null) return null;
        if (File(p.join(rootPath, 'pubspec.yaml')).existsSync()) {
          return p.normalize(p.absolute(rootPath));
        }
      }
    } catch (_) {}
    return null;
  }

  /// Resolves [rootUri] from package_config (absolute `file:` or relative to the config directory).
  String? _packageConfigRootPath(String rootUriStr, String packageConfigDirectory) {
    final u = Uri.tryParse(rootUriStr);
    if (u == null) return null;
    if (u.hasScheme) {
      if (u.isScheme('file')) return p.fromUri(u);
      return null;
    }
    return p.normalize(p.join(packageConfigDirectory, rootUriStr));
  }

  String? _findMeyeRootLegacyPubspecWalk(Directory start) {
    var dir = Directory(p.normalize(p.absolute(start.path)));
    for (var depth = 0; depth < _maxParentSearchDepth; depth++) {
      final pubspecFile = File(p.join(dir.path, 'pubspec.yaml'));
      if (pubspecFile.existsSync()) {
        final name = _readPubspecPackageNameSync(pubspecFile);
        if (name == 'meye') return dir.path;
      }
      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
    return null;
  }

  String? _readPubspecPackageNameSync(File pubspecFile) {
    try {
      for (final line in pubspecFile.readAsLinesSync()) {
        final trimmed = line.trimLeft();
        if (trimmed.startsWith('name:')) {
          return trimmed.substring('name:'.length).trim();
        }
      }
    } catch (_) {}
    return null;
  }

  String _resolveCoreDependencyYaml({
    required String packageRoot,
    required String coreVersion,
    required String? localOverride,
  }) {
    if (localOverride != null && localOverride.trim().isNotEmpty) {
      final overridePath = p.normalize(p.absolute(localOverride));
      return 'path: ${overridePath.replaceAll('\\', '/')}';
    }
    final isLocal = Directory(p.join(packageRoot, '.git')).existsSync();
    if (isLocal) {
      return 'path: ${packageRoot.replaceAll('\\', '/')}';
    }
    return '^$coreVersion';
  }
}

class _PubspecInfo {
  final String name;
  final String version;
  _PubspecInfo({required this.name, required this.version});
}
