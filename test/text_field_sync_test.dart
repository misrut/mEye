// A text field keeps its controller for the life of the page. TextFieldSync decides when that controller must
// follow the data (a bottom sheet reopened for another record) and when it must be left alone (the user typing).
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/utils/TextFieldSync.dart';

String? next(String controller, dynamic data, String? lastSeen) =>
    TextFieldSync.nextText(controllerText: controller, data: data, lastSeen: lastSeen);

void main() {
  test('first build never overwrites', () {
    expect(next('anything', 'x', null), isNull);
  });

  test('sheet reopened for another record: data changed since the last build', () {
    // sheet showed "Fabric"; the data is replaced with "Fit" while the sheet is closed
    expect(next('Fabric', 'Fit', 'Fabric'), 'Fit');
  });

  test('data reset to empty or null clears the text', () {
    expect(next('typed', null, 'typed2'), '');
    expect(next('typed', '', 'typed2'), '');
  });

  test('the user typing is left alone until the data catches up', () {
    // controller already holds "ab", data still holds "a" (updateData has not landed)
    expect(next('ab', 'a', 'a'), isNull);
    // data catches up: nothing to change
    expect(next('ab', 'ab', 'a'), isNull);
  });

  test('number fields: typed text and stored number agree', () {
    expect(next('1.', 1.0, '0.5'), isNull); // "1." parses to 1.0
    expect(next('1.50', 1.5, '1.5'), isNull);
    expect(next('12', 12, '1'), isNull);
    // a different number from outside still wins
    expect(next('12', 40, '12'), '40');
  });

  test('same text reached from outside is not rewritten', () {
    expect(next('Linen', 'Linen', 'Cotton'), isNull);
  });

  test('textFor', () {
    expect(TextFieldSync.textFor(null), '');
    expect(TextFieldSync.textFor(3), '3');
    expect(TextFieldSync.textFor('a'), 'a');
  });
}
