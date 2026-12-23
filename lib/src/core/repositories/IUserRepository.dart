import 'dart:async';
import 'package:meye/src/core/config/MiDataKeys.dart';
import 'package:meye/src/core/repositories/APIRepository.dart';
import 'package:meye/src/core/repositories/StorageRepository.dart';

abstract class IUserRepository {
  final APIRepository apiRepository;
  final StorageRepository storageRepository;
  final MiDataKeys dataKeys;

  Map? user;

  IUserRepository({
    required this.apiRepository,
    required this.storageRepository,
    this.dataKeys = const MiDataKeys(),
  }) : user = null;

  Map? get userDetails => user;

  Future<Map?> getUserFromAPI() async {
    return null;
  }

  Future<void> setUser(Map user) async {
    this.user = user;
    await storageRepository.write(
        key: dataKeys.userStorageKey, value: user[dataKeys.userId]);
  }

  void clear() {
    storageRepository.delete(key: dataKeys.userStorageKey);
    user = null;
  }
}
