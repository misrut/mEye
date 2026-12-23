import 'package:flutter_test/flutter_test.dart';
import 'package:meye/meye.dart';

/// APIRepository and StorageRepository have heavy constructors (Dio, secure
/// storage), so the fakes implement the types and only override what the test
/// touches. Anything else is routed to noSuchMethod.
class _FakeApi implements APIRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorage implements StorageRepository {
  final Map<String, String> writes = {};
  final List<String> deletes = [];

  @override
  Future<void> write({required String key, required String value}) async {
    writes[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    deletes.add(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('setUser assigns the base user field and writes the USER_ID storage key',
      () async {
    final storage = _FakeStorage();
    final repo = MiUserRepository(
      apiRepository: _FakeApi(),
      storageRepository: storage,
    );
    final user = {'USER_ID': '705'};

    await repo.setUser(user);

    expect(repo.user, same(user));
    expect(storage.writes, {'USER_ID': '705'});
  });

  test('clear() deletes the USER_ID storage key and forgets the user', () async {
    final storage = _FakeStorage();
    final repo = MiUserRepository(
      apiRepository: _FakeApi(),
      storageRepository: storage,
    );
    await repo.setUser({'USER_ID': '705'});

    repo.clear();

    expect(storage.deletes, ['USER_ID']);
    expect(repo.user, isNull);
  });
}
