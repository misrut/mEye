import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/repositories/IUserRepository.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class UpdateGlobalDataAction extends MiAction {
  static const String actionType = 'updateGlobalData';

  const UpdateGlobalDataAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    final String? key = action['key'] as String?;
    if (key == null) {
      return data;
    }

    dynamic resolvedValue = resolve(
      action['value'],
      cubit,
      data,
      widgetArgs,
      deep: true,
      canReturnNull: true,
    );

    DataUtil.updateGlobalValue(
      keyPath: DataUtil.extractKey(key: key),
      value: resolvedValue,
      context: cubit.context,
    );
    return data;
  }
}
