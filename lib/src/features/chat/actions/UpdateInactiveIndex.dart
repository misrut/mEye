import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class UpdateInactiveIndexAction extends MiAction {
  static const String actionType = 'updateInactiveIndex';

  const UpdateInactiveIndexAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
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
