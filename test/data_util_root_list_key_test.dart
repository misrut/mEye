import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

/// Resolves [key] with the real [DataUtil.getValue] (it needs a BuildContext).
Future<dynamic> _read(WidgetTester tester, Map data, Map widgetArgs, String key) async {
  dynamic result;
  await tester.pumpWidget(Builder(builder: (context) {
    result = DataUtil.getValue(key: key, data: data, extraArgs: widgetArgs, context: context);
    return const SizedBox();
  }));
  return result;
}

Map _pageData() => {
      'GALLERY': [
        {'S3_KEY': '48/a.webp', 'USED_IN': 'Amla', 'PICKED': true},
        {'S3_KEY': '48/b.webp', 'USED_IN': null, 'PICKED': false},
      ],
      'GALLERY_MERCHANTS': [
        {'MERCH_ID': 48, 'MERCH_NAME': '360 Organic'},
      ],
    };

void main() {
  group('DataUtil.updateWidgetArgs with a root list key', () {
    test('a plain list key is appended to the scope (unchanged)', () {
      final args = DataUtil.updateWidgetArgs({}, [r'${GALLERY}', r'${[1]}']);
      expect(args['keys'], [r'${GALLERY}', r'${[1]}']);
    });

    test('a root list key starts the scope again from the page data', () {
      final rowScope = DataUtil.updateWidgetArgs({}, [r'${GALLERY_MERCHANTS}', r'${[0]}']);
      final args = DataUtil.updateWidgetArgs(rowScope, [r'${root.GALLERY}', r'${[1]}']);
      expect(args['keys'], [r'${GALLERY}', r'${[1]}']);
    });

    testWidgets('a row of a root-keyed list reads its own fields', (tester) async {
      final args = DataUtil.updateWidgetArgs({}, [r'${root.GALLERY}', r'${[0]}']);
      expect(await _read(tester, _pageData(), args, r'${USED_IN}'), 'Amla');
      expect(await _read(tester, _pageData(), args, r'${S3_KEY}'), '48/a.webp');
    });

    // The regression this guards: the item page's photo sheet, opened from a merchant row
    // ("Choose from any merchant"), listed `${root.GALLERY}` and every row read null.
    testWidgets('inside a sheet opened from another list row', (tester) async {
      final merchantRow = DataUtil.updateWidgetArgs({}, [r'${GALLERY_MERCHANTS}', r'${[0]}']);
      final photoRow = DataUtil.updateWidgetArgs(merchantRow, [r'${root.GALLERY}', r'${[0]}']);
      expect(await _read(tester, _pageData(), photoRow, r'${USED_IN}'), 'Amla');
      expect(await _read(tester, _pageData(), photoRow, r'${root.GALLERY_MERCHANTS.[0].MERCH_NAME}'),
          '360 Organic');
    });

    test('a write from a row of a root-keyed list lands on that row', () {
      final data = _pageData();
      final args = DataUtil.updateWidgetArgs({}, [r'${root.GALLERY}', r'${[1]}']);
      DataUtil.updateValue(key: r'${PICKED}', value: true, data: data, extraArgs: args);
      expect(data['GALLERY'][1]['PICKED'], isTrue);
      expect(data['GALLERY'][0]['PICKED'], isTrue);
      expect(data.containsKey('PICKED'), isFalse);
    });
  });
}
