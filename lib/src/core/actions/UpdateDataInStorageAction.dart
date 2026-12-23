import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/bloc/AppBloc/AppBloc.dart';

class UpdateDataInStorageAction extends MiAction {
  static const String actionType = 'updateDataInStorage';

  const UpdateDataInStorageAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    dynamic resolvedValue = resolve(
      action['value'],
      cubit,
      data,
      widgetArgs,
      deep: true,
      canReturnNull: true,
    );
    print(cubit.context.read<AppBloc>().state.globalData);
    String key = DataUtil.extractKey(key: action['key'].toString());
    if (resolvedValue != null) {
      await cubit.storageRepository?.write(
        key: key,
        value: resolvedValue.toString(),
      );
    } else {
      await cubit.storageRepository?.delete(key: key);
    }
    return data;
  }
}
