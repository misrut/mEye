import 'package:flutter_test/flutter_test.dart';
import 'package:meye/meye.dart';

void main() {
  test('User reads default keys', () {
    const user = User(data: {
      'USER_ID': 705,
      'MERCH_ID': 48,
      'MERCH_ROLE': 'Owner',
      'USER_TYPE': 'Merchant',
      'MERCHANT_TYPE': 'Restaurant',
    });
    expect(user.userId, '705');
    expect(user.merchId, '48');
    expect(user.role, 'Owner');
    expect(user.userType, 'Merchant');
    expect(user.merchantType, 'Restaurant');
    expect(user.isEmpty, isFalse);
  });

  test('User.empty is empty', () {
    expect(User.empty.isEmpty, isTrue);
  });

  test('User honours custom keys', () {
    const user = User(
      data: {'uid': '9'},
      keys: MiDataKeys(userId: 'uid'),
    );
    expect(user.userId, '9');
  });
}
