import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

class MiUserRepository extends IUserRepository {
  final APIRepository apiRepository;
  final StorageRepository storageRepository;
  Map<String, dynamic>? _user;

  MiUserRepository({
    required this.apiRepository,
    required this.storageRepository,
  })  : _user = null,
        super(
            apiRepository: apiRepository, storageRepository: storageRepository);

  @override
  Future<Map<String, dynamic>?> getUserFromAPI() async {
    if (_user != null) return _user;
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
