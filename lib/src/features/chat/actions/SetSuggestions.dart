import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class SetSuggestionsAction extends MiAction {
  static const String actionType = 'setSuggestions';

  const SetSuggestionsAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    DataUtil.updateValue(
      key: "\${${ChatCubit.suggestionsKey}}",
      value: action['suggestions'],
      data: data,
      extraArgs: {},
    );
    return data;
  }
}
