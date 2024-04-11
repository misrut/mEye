import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class UpdateDataInStorageAction extends MiAction {
  static const String actionType = 'updateDataInStorage';

  const UpdateDataInStorageAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic resolvedValue = resolve(
      action['value'],
      cubit,
      data,
      widgetArgs,
      deep: true,
      canReturnNull: true,
    );
    String key = DataUtil.extractKey(key: action['key']);
    if (resolvedValue != null) {
      await cubit.storageRepository?.write(
        key: key,
        value: resolvedValue,
      );
    } else {
      await cubit.storageRepository?.delete(key: key);
    }
    return data;
  }
}
