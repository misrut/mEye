import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';

class ClearSuggestionsAction extends MiAction {
  static const String actionType = 'clearSuggestions';

  const ClearSuggestionsAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    DataUtil.updateValue(
      key: "\${${ChatCubit.suggestionsKey}}",
      value: [],
      data: data,
      extraArgs: widgetArgs,
    );
    return data;
  }
}
