import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard: mEye is domain-neutral. Domain storage keys, Misrut API
/// workflow/action names, Misrut routes and Misrut hosts must not appear in
/// `lib/` (except in the allowlisted files below).
///
/// This test is EXPECTED to fail until the domain code has been moved out of
/// mEye. Every hit is reported as `file:line:literal`.
const _allowlist = [
  'lib/src/core/config/MiDataKeys.dart',
  'lib/src/core/constants/Constants.dart',
];

final _domainCaseSensitive = RegExp(
  r"(?<![\w-])(USER_ID|MERCH_ID|MERCH_ROLE|USER_TYPE|MERCHANT_TYPE|MERCH_[A-Z_]+|CUST_[A-Z_]+|DELIVERY_BOY\w*|ORGANIZATION_ID|ORG_ROLE|MY_PRIVILEGES|TOKEN|getUserDetails|getSaleBatches|getKOTHTML)(?![\w-])",
);

final _domainCaseInsensitive = RegExp(
  r"\b(misrut|foodla)\b",
  caseSensitive: false,
);

final _routeLiteral = RegExp(
  r"""['"]/(gl|opn|papi|uiPath|oUIPath|gauth|googleAuth|phoneAuth|appleAuth|newAppleAuth|order-details|assign-team|request-payment|chatbot|purchase-ordering-confirm-order)['"]""",
);

final _hostLiteral = RegExp(
  r"""https?://[^'"\s]*(misrut|192\.168\.)""",
);

final _patterns = [
  _domainCaseSensitive,
  _domainCaseInsensitive,
  _routeLiteral,
  _hostLiteral,
];

void main() {
  test('lib/ contains no Misrut domain literals, routes or hosts', () {
    final hits = <String>[];

    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in files) {
      final rel = file.path.replaceAll('\\', '/');
      if (_allowlist.any(rel.endsWith)) continue;

      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trim().startsWith('//')) continue;
        for (final pattern in _patterns) {
          for (final match in pattern.allMatches(line)) {
            hits.add('$rel:${i + 1}:${match.group(0)}');
          }
        }
      }
    }

    expect(
      hits,
      isEmpty,
      reason: 'Domain literals found in lib/ (${hits.length} hits):\n'
          '${hits.join('\n')}',
    );
  });
}
