import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageRepository {
  final _storage = const FlutterSecureStorage();

  const StorageRepository();

  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> get({required String key}) async {
    String? value = await _storage.read(key: key);
    return value;
  }

  Future<void> delete({required String key}) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.delete(key: 'TOKEN');
    await _storage.delete(key: 'USER_ID');
  }
}
