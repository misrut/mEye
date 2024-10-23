import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SelectSuggestionAction extends MiAction {
  static const String actionType = 'selectSuggestion';

  const SelectSuggestionAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    dynamic suggestionAction =
        resolve(action['action'], cubit, data, widgetArgs);
    data = await cubit.resolveAction(
      action: [
        {
          "actionType": "clearTextField",
        },
        {
          "actionType": "clearSuggestions",
        },
        suggestionAction,
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
