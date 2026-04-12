import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';

class UpdateInactiveIndexAction extends MiAction {
  static const String actionType = 'updateInactiveIndex';

  const UpdateInactiveIndexAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (action['index'] != null) {
      DataUtil.updateValue(
        key: ChatCubit.inactiveIndexKey,
        value: action['index'],
        data: data,
        extraArgs: {},
      );
    }
    return data;
  }
}
