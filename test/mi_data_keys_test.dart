import 'package:flutter_test/flutter_test.dart';
import 'package:meye/meye.dart';

void main() {
  test('defaults equal Misrut literals', () {
    const keys = MiDataKeys.defaults;
    expect(keys.userId, 'USER_ID');
    expect(keys.merchId, 'MERCH_ID');
    expect(keys.merchRole, 'MERCH_ROLE');
    expect(keys.userType, 'USER_TYPE');
    expect(keys.merchantType, 'MERCHANT_TYPE');
    expect(keys.userStorageKey, 'USER_ID');
    expect(keys.tokenStorageKey, 'TOKEN');
    expect(keys.responseDataKey, 'DATA');
    expect(keys.userWorkflow, 'user');
    expect(keys.getUserDetailsAction, 'getUserDetails');
  });

  test('storage keys are stable', () {
    expect(
      MiDataKeys.defaults.userStorageKey == 'USER_ID' &&
          MiDataKeys.defaults.tokenStorageKey == 'TOKEN',
      isTrue,
    );
  });

  test('override keeps other defaults', () {
    const keys = MiDataKeys(userId: 'uid');
    expect(keys.userId, 'uid');
    expect(keys.merchId, 'MERCH_ID');
  });

  test('defaults is const-canonical', () {
    expect(identical(MiDataKeys.defaults, const MiDataKeys()), isTrue);
  });
}
