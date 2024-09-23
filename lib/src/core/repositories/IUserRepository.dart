import 'dart:async';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

abstract class IUserRepository {
  final APIRepository apiRepository;
  final StorageRepository storageRepository;

  Map<String, dynamic>? user;

  IUserRepository({
    required this.apiRepository,
    required this.storageRepository,
  }) : user = null;

  Map<String, dynamic>? get userDetails => user;

  Future<Map<String, dynamic>?> getUserFromAPI() async {
    return null;
  }

  Future<void> setUser(Map<String, dynamic> user) async {
    user = user;
    await storageRepository.write(key: 'USER_ID', value: user['USER_ID']);
  }

  void clear() {
    storageRepository.delete(key: 'USER_ID');
    user = null;
  }
}
