import 'dart:async';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

abstract class IUserRepository {
  final APIRepository apiRepository;
  final StorageRepository storageRepository;

  Map? user;

  IUserRepository({
    required this.apiRepository,
    required this.storageRepository,
  }) : user = null;

  Map? get userDetails => user;

  Future<Map?> getUserFromAPI() async {
    return null;
  }

  Future<void> setUser(Map user) async {
    user = user;
    await storageRepository.write(key: 'USER_ID', value: user['USER_ID']);
  }

  void clear() {
    storageRepository.delete(key: 'USER_ID');
    user = null;
  }
}
