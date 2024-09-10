import 'dart:async';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

abstract class IUserRepository {

  final Map<String, dynamic>? _user;

  IUserRepository({
    required APIRepository apiRepository,
    required StorageRepository storageRepository,
  })  : _user = null;

  Map<String, dynamic>? get user => _user;

  Future<Map<String, dynamic>?> getUserFromAPI() async {
    return null;
  }

  Future<void> setUser(Map<String, dynamic> user) async {}

  void clear() {}
}
