import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class AppConfigGenerator {
  static Future<void> generate({required String appConfigDir}) async {
    final configDir = Directory(appConfigDir);
    final appConfigJsonPath = p.join(configDir.path, 'app_config.json');
    final routesDir = Directory(p.join(configDir.path, 'routes'));

    if (!File(appConfigJsonPath).existsSync()) {
      throw StateError('app_config.json not found: $appConfigJsonPath');
    }

    final appConfig = jsonDecode(await File(appConfigJsonPath).readAsString()) as Map;
    final data = (appConfig['data'] as Map?) ?? <String, Object?>{};
    final routesOrder = (data['routesOrder'] as List?)?.cast<dynamic>() ?? const <dynamic>[];
    final dataWithoutRoutesOrder = Map<String, Object?>.fromEntries(
      data.entries.where((e) => e.key != 'routesOrder').map(
            (e) => MapEntry(e.key.toString(), e.value),
          ),
    );

    final discovered = await _discoverRoutes(routesDir);
    final orderedPaths = _buildOrderedRoutes(
      routesOrder.map((e) => e.toString()).toList(),
      discovered,
    );

    final routes = LinkedHashMap<String, Object?>();
    for (final path in orderedPaths) {
      final page = discovered[path];
      if (page != null) routes[path] = page;
    }

    final unified = <String, Object?>{
      'service': appConfig['service'],
      'feature': appConfig['feature'],
      'platform': appConfig['platform'],
      'data': <String, Object?>{
        'routes': routes,
        ...dataWithoutRoutesOrder,
      },
    };

    final generatedDir = Directory(p.join(configDir.path, 'generated'));
    await generatedDir.create(recursive: true);

    final generatedJsonPath = p.join(generatedDir.path, 'app_config.json');
    await File(generatedJsonPath).writeAsString(const JsonEncoder.withIndent('    ').convert(unified));

    final gDartPath = p.join(generatedDir.path, 'app_config.g.dart');
    final jsonInline = jsonEncode(unified);
    final content =
        "// ignore_for_file: non_constant_identifier_names\nString app_configPageJson = r'''\n$jsonInline\n''';\n";
    await File(gDartPath).writeAsString(content);
  }

  static Future<Map<String, Object?>> _discoverRoutes(Directory routesDir) async {
    final result = <String, Object?>{};
    if (!routesDir.existsSync()) return result;

    await for (final ent in routesDir.list(recursive: true, followLinks: false)) {
      if (ent is! File) continue;
      if (p.basename(ent.path) != 'page.json') continue;

      Map<String, dynamic> data;
      try {
        data = jsonDecode(await ent.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final pageJson = data['page'];
      if (pageJson is! Map) continue;

      final pageLevel = <String, Object?>{};
      for (final e in data.entries) {
        if (e.key == 'page') continue;
        pageLevel[e.key] = e.value;
      }

      Map<String, Object?> mergedPage;
      if (pageLevel.isNotEmpty) {
        final existingMeta = pageJson['metadata'];
        final mergedMeta = <String, Object?>{};
        if (existingMeta is Map) {
          for (final e in existingMeta.entries) {
            mergedMeta[e.key.toString()] = e.value;
          }
        }
        mergedMeta.addAll(pageLevel);

        final withoutMeta = <String, Object?>{};
        for (final e in pageJson.entries) {
          if (e.key.toString() == 'metadata') continue;
          withoutMeta[e.key.toString()] = e.value;
        }
        mergedPage = LinkedHashMap.of({'metadata': mergedMeta, ...withoutMeta});
      } else {
        mergedPage = Map<String, Object?>.fromEntries(
          pageJson.entries.map((e) => MapEntry(e.key.toString(), e.value)),
        );
      }

      final relDir = p.relative(p.dirname(ent.path), from: routesDir.path);
      final normalized = relDir == '.' ? '' : relDir;
      final routePath = _fsPathToRoutePath(normalized);
      result[routePath] = mergedPage;
    }
    return result;
  }

  static List<String> _buildOrderedRoutes(List<String> routesOrder, Map<String, Object?> discovered) {
    final orderSet = routesOrder.toSet();
    final presentInOrder = routesOrder.where(discovered.containsKey).toList();
    final missing = discovered.keys.where((r) => !orderSet.contains(r)).toList();
    final nonWildcard = missing.where((r) => !_isWildcardRoute(r)).toList()..sort();
    final wildcard = missing.where(_isWildcardRoute).toList()..sort();
    return [...presentInOrder, ...nonWildcard, ...wildcard];
  }

  static bool _isWildcardRoute(String routePath) {
    return routePath.contains('/:') || routePath.startsWith(':');
  }

  static String _fsPathToRoutePath(String relativeDirFromRoutes) {
    if (relativeDirFromRoutes.trim().isEmpty) return '/';
    final normalized = relativeDirFromRoutes.replaceAll('\\', '/').replaceAll(RegExp(r'^/+|/+$'), '');
    if (normalized.isEmpty) return '/';
    final segments = normalized.split('/').where((s) => s.isNotEmpty).toList();
    final routeSegments = <String>[];
    for (final seg in segments) {
      if (seg.startsWith('[') && seg.endsWith(']') && seg.length > 2) {
        routeSegments.add(':${seg.substring(1, seg.length - 1)}');
      } else {
        routeSegments.add(seg);
      }
    }
    return '/${routeSegments.join('/')}';
  }
}

