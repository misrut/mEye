import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';

class MiUserRepository extends IUserRepository {
  Map<String, dynamic>? _user;

  MiUserRepository({
    required super.apiRepository,
    required super.storageRepository,
  })  : _user = null;

  @override
  Future<Map<String, dynamic>?> getUserFromAPI() async {
    String? userId = await storageRepository.get(key: 'USER_ID');
    if (userId != null) {
      Map<String, dynamic> data = await apiRepository.post(
        path: '/gl',
        data: {
          Constants.workflow: "user",
          Constants.action: "getUserDetails",
          'USER_ID': userId,
        },
      );
      _user = data['DATA'];
      _user?['baseUrl'] = apiRepository.baseUrl;
      return _user;
    }
    return null;
  }

  @override
  Map<String, dynamic>? get user => _user;
}
