import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/repositories/IUserRepository.dart';
import 'package:meye/src/core/utils/ConditionalsUtil.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class _FakeUserRepository implements IUserRepository {
  @override
  Map? user;

  _FakeUserRepository(this.user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Resolves [key] with the real [DataUtil.getValue] against a fake logged-in user.
Future<dynamic> _resolve(WidgetTester tester, Map? user, String key) async {
  dynamic result;
  await tester.pumpWidget(
    RepositoryProvider<IUserRepository>.value(
      value: _FakeUserRepository(user),
      child: Builder(builder: (context) {
        result = DataUtil.getValue(
          key: key,
          data: {},
          extraArgs: {},
          context: context,
        );
        return const SizedBox();
      }),
    ),
  );
  return result;
}

void main() {
  final user = {
    'USER_ID': '705',
    'MERCH_NAME': 'MERCHANT 1',
    'MY_PRIVILEGES': {
      'ORG': {
        'orders': {'access': true},
      },
      'USER': {
        'platform': {'manage_access': true},
      },
      'SETTINGS': {
        'access': {'locked_message': 'Upgrade your plan'},
      },
    },
  };

  group('DataUtil.getValue with global.user paths', () {
    testWidgets('a one-level key still returns the value', (tester) async {
      expect(await _resolve(tester, user, r'${global.user.MERCH_NAME}'), 'MERCHANT 1');
    });

    // The regression this guards: a deeper path used to return the whole
    // MY_PRIVILEGES map, so `equalsTo <map> true` was always false and every
    // MY_PRIVILEGES lock stayed closed.
    testWidgets('a nested path resolves to the leaf boolean', (tester) async {
      expect(
        await _resolve(tester, user, r'${global.user.MY_PRIVILEGES.USER.platform.manage_access}'),
        isTrue,
      );
      expect(
        await _resolve(tester, user, r'${global.user.MY_PRIVILEGES.ORG.orders.access}'),
        isTrue,
      );
    });

    testWidgets('a nested path resolves to a string leaf', (tester) async {
      expect(
        await _resolve(tester, user, r'${global.user.MY_PRIVILEGES.SETTINGS.access.locked_message}'),
        'Upgrade your plan',
      );
    });

    testWidgets('a missing leaf is null, not the parent map', (tester) async {
      expect(
        await _resolve(tester, user, r'${global.user.MY_PRIVILEGES.ORG.inventory.access}'),
        isNull,
      );
    });

    testWidgets('no MY_PRIVILEGES (failed load) resolves to null', (tester) async {
      expect(
        await _resolve(tester, {'USER_ID': '705'}, r'${global.user.MY_PRIVILEGES.USER.platform.manage_access}'),
        isNull,
      );
    });

    testWidgets('the Settings card condition shows only for a platform admin', (tester) async {
      dynamic show(Object? manageAccess) => ConditionalsUtil.resolveCondition(
            conditionMap: {
              'condition': ['equalsTo', r'${global.user.MY_PRIVILEGES.USER.platform.manage_access}', true],
              'true': 'card',
              'false': 'hidden',
            },
            getValue: (key) => key == r'${global.user.MY_PRIVILEGES.USER.platform.manage_access}'
                ? manageAccess
                : key,
          );
      expect(show(true), 'card');
      expect(show(null), 'hidden');
      expect(show(<String, dynamic>{'USER': {}}), 'hidden');
    });
  });
}
