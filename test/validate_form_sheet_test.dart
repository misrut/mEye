// validateForm with "target": "sheet" runs the validators of a bottom sheet shown with "form": true
// (cubit.formKeySheet); the page form (cubit.formKey) is untouched. The tracking-link regex is the one the
// merchant app's external-dispatch sheet uses (it must match the server rule in delivery/dispatchExternal).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/actions/ValidateFormAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/exception/ValidationException.dart';

class _FakeCubit extends Fake implements MiCubit {
  @override
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  final GlobalKey<FormState> formKeySheet = GlobalKey<FormState>();
}

const _linkRegex = r'^(https?://[^\s/?#@]+([/?#]\S*)?)?$';

Future<void> _pumpSheetForm(WidgetTester tester, _FakeCubit cubit, String text) {
  return tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Form(
        key: cubit.formKeySheet,
        child: TextFormField(
          key: ValueKey(text),
          initialValue: text,
          validator: (v) => RegExp(_linkRegex).hasMatch(v ?? '') ? null : 'bad link',
        ),
      ),
    ),
  ));
}

Future<bool> _passes(_FakeCubit cubit, {String target = 'sheet'}) async {
  try {
    await const ValidateFormAction().execute(cubit, null, {'target': target}, {});
    return true;
  } on ValidationException {
    return false;
  }
}

void main() {
  testWidgets('sheet form: valid, blank and invalid links', (tester) async {
    final cubit = _FakeCubit();
    for (final ok in ['', 'https://track.example.com/AB12?x=1#y', 'http://a.com']) {
      await _pumpSheetForm(tester, cubit, ok);
      expect(await _passes(cubit), isTrue, reason: ok);
    }
    for (final bad in [
      'javascript:alert(1)',
      'ftp://a.com/x',
      'https://good.com@evil.com/x',
      'https://a.com/a b',
      'track.example.com',
    ]) {
      await _pumpSheetForm(tester, cubit, bad);
      expect(await _passes(cubit), isFalse, reason: bad);
    }
  });

  testWidgets('target sheet with no form sheet open does nothing', (tester) async {
    final cubit = _FakeCubit();
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(await _passes(cubit), isTrue);
  });

  testWidgets('the page form is not touched by target sheet', (tester) async {
    final cubit = _FakeCubit();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Form(
          key: cubit.formKey,
          child: TextFormField(initialValue: 'x', validator: (_) => 'page invalid'),
        ),
      ),
    ));
    expect(await _passes(cubit), isTrue); // sheet target: no sheet form mounted
    expect(await _passes(cubit, target: 'page'), isFalse); // page form still validates as before
  });
}
