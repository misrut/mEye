import 'package:meye/meye.dart';

class MyUserRepository extends IUserRepository {
  Map? _user;

  MyUserRepository({
    required super.apiRepository,
    required super.storageRepository,
  }) : _user = null;

  @override
  Future<Map?> getUserFromAPI() async {
    // TODO: implement API call to fetch current user.
    return _user;
  }

  @override
  Map? get user => _user;

  @override
  Future<void> setUser(Map user) async {
    _user = user;
    await storageRepository.write(
        key: MiDataKeys.defaults.userStorageKey, value: user[MiDataKeys.defaults.userId].toString());
  }

  @override
  void clear() {
    storageRepository.delete(key: MiDataKeys.defaults.userStorageKey);
    _user = null;
  }
}
