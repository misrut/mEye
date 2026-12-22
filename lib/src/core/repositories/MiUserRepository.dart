import 'package:meye/src/core/config/MiDataKeys.dart';
import 'package:meye/src/core/constants/Constants.dart';
import 'package:meye/src/core/repositories/IUserRepository.dart';

class MiUserRepository extends IUserRepository {
  MiUserRepository({
    required super.apiRepository,
    required super.storageRepository,
    super.dataKeys = MiDataKeys.defaults,
  });

  @override
  Future<Map?> getUserFromAPI() async {
    String? userId =
        await storageRepository.get(key: dataKeys.userStorageKey);
    if (userId != null) {
      Map data = await apiRepository.post(
        path: dataKeys.userApiPath,
        data: {
          Constants.workflow: dataKeys.userWorkflow,
          Constants.action: dataKeys.getUserDetailsAction,
          dataKeys.userId: userId,
        },
      );
      user = data[dataKeys.responseDataKey];
      return user;
    }
    return null;
  }
}
