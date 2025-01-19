import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class InFlowAction extends MiAction {
  static const String actionType = 'inFlow';

  const InFlowAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? inputMessage =
        resolve(action['inputMessage'], cubit, data, widgetArgs)?.toString();
    String? nextAction = resolve(action['nextAction'], cubit, data, widgetArgs);
    data = await cubit.resolveAction(
      action: [
        {
          "actionType": "clearTextField",
        },
        {
          "actionType": "clearSuggestions",
        },
        if (inputMessage != null)
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": inputMessage,
              "sentByClient": true,
            }
          },
        nextAction,
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
