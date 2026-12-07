// L4 (foodla DevPlans/shipping-labels/senior-review-before-go-live.md): isEmpty / isNotEmpty must answer for every value
// type. Before the fix only Lists worked; a String or Map threw a TypeError that MiCubit swallowed.
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/utils/ConditionalsUtil.dart';

bool check(String operator, dynamic value) {
  final values = <String, dynamic>{r'${V}': value};
  return ConditionalsUtil.resolveCondition(
    conditionMap: {
      'condition': [operator, r'${V}'],
      'true': true,
      'false': false,
    },
    getValue: (key) => values.containsKey(key) ? values[key] : key,
  ) as bool;
}

void main() {
  group('isEmpty / isNotEmpty', () {
    test('lists and null behave exactly as before', () {
      expect(check('isEmpty', <dynamic>[]), isTrue);
      expect(check('isEmpty', [1]), isFalse);
      expect(check('isEmpty', null), isTrue);
      expect(check('isNotEmpty', <dynamic>[]), isFalse);
      expect(check('isNotEmpty', [1]), isTrue);
      expect(check('isNotEmpty', null), isFalse);
    });

    test('strings: blank is empty (used to throw)', () {
      expect(check('isEmpty', ''), isTrue);
      expect(check('isEmpty', '   '), isTrue);
      expect(check('isEmpty', 'notes'), isFalse);
      expect(check('isNotEmpty', ''), isFalse);
      expect(check('isNotEmpty', 'notes'), isTrue);
    });

    test('maps and other iterables (used to throw)', () {
      expect(check('isEmpty', <String, dynamic>{}), isTrue);
      expect(check('isEmpty', {'a': 1}), isFalse);
      expect(check('isEmpty', <int>{}), isTrue);
      expect(check('isNotEmpty', {'a': 1}), isTrue);
    });

    test('numbers and booleans are never empty', () {
      expect(check('isEmpty', 0), isFalse);
      expect(check('isEmpty', false), isFalse);
      expect(check('isNotEmpty', 42), isTrue);
    });
  });
}
