import 'dart:io';

import 'package:path/path.dart' as p;

class TemplateEngine {
  String render(String template, Map<String, String> variables) {
    var out = template;
    if (out.startsWith('\n')) out = out.substring(1);
    for (final e in variables.entries) {
      out = out.replaceAll('{{${e.key}}}', e.value);
    }
    return out;
  }

  Future<void> writeFile({
    required String root,
    required String relativePath,
    required String content,
    required Map<String, String> variables,
  }) async {
    final rendered = render(content, variables);
    final absPath = p.join(root, relativePath);
    final parent = Directory(p.dirname(absPath));
    await parent.create(recursive: true);
    await File(absPath).writeAsString(rendered);
  }
}

