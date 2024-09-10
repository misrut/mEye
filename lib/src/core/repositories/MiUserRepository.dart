import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

class MiUserRepository implements IUserRepository {
  final APIRepository _apiRepository;
  final StorageRepository _storageRepository;
  Map<String, dynamic>? _user;

  MiUserRepository({
    required APIRepository apiRepository,
    required StorageRepository storageRepository,
  })  : _user = null,
        _apiRepository = apiRepository,
        _storageRepository = storageRepository;

  @override
  void clear() {
    _storageRepository.delete(key: 'USER_ID');
    _user = null;
  }

  @override
  Future<Map<String, dynamic>?> getUserFromAPI() async {
    if (_user != null) return _user;
    String? userId = await _storageRepository.get(key: 'USER_ID');
    if (userId != null) {
      Map<String, dynamic> data = await _apiRepository.post(
        path: '/gl',
        data: {
          Constants.workflow: "user",
          Constants.action: "getUserDetails",
          'USER_ID': userId,
        },
      );
      _user = data['DATA'];
      _user?['baseUrl'] = _apiRepository.baseUrl;
      return _user;
    }
    return null;
  }

  @override
  Future<void> setUser(Map<String, dynamic> user) async{
    _user = user;
    await _storageRepository.write(key: 'USER_ID', value: user['USER_ID']);
  }

  @override
  Map<String, dynamic>? get user => _user;
}
