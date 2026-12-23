import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meye/src/core/config/MiDataKeys.dart';

class StorageRepository {
  final _storage = const FlutterSecureStorage();

  Map _data = {};

  final MiDataKeys dataKeys;

  StorageRepository({
    Map data = const {},
    this.dataKeys = const MiDataKeys(),
  }) : _data = data;

  Future<void> init() async {
    _data = await _storage.readAll();
  }

  void clear() {
    _data = {};
  }

  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
    _data = await _storage.readAll();
  }

  Future<String?> get({required String key}) async {
    String? value = await _storage.read(key: key);
    return value;
  }

  String? readSync({required String key}) {
    String? value = _data[key];
    return value;
  }

  Future<void> delete({required String key}) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.delete(key: dataKeys.tokenStorageKey);
    await _storage.delete(key: dataKeys.userStorageKey);
  }
}
