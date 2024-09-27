import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';

class MiUserRepository extends IUserRepository {
  Map? _user;

  MiUserRepository({
    required super.apiRepository,
    required super.storageRepository,
  })  : _user = null;

  @override
  Future<Map?> getUserFromAPI() async {
    String? userId = await storageRepository.get(key: 'USER_ID');
    if (userId != null) {
      Map data = await apiRepository.post(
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
  Map? get user => _user;
}
