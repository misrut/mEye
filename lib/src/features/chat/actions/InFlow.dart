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
    String? imageUrl =
        resolve(action['imageUrl'], cubit, data, widgetArgs)?.toString();
    dynamic nextAction = resolve(action['nextAction'], cubit, data, widgetArgs);

    List actionsToExecute = [
      {
        "actionType": "clearTextField",
      },
      {
        "actionType": "clearSuggestions",
      },
    ];

    // Add text message if inputMessage is provided
    if (inputMessage != null) {
      actionsToExecute.add({
        "actionType": "addMessage",
        "message": {
          "component": "message",
          "text": inputMessage,
          "sentByClient": true,
        }
      });
    }

    // Add image message if imageUrl is provided
    if (imageUrl != null) {
      actionsToExecute.add({
        "actionType": "addMessage",
        "message": {
          "component": "message",
          "messageType": "image",
          "imageUrl": imageUrl,
          "sentByClient": true,
        }
      });
    }

    actionsToExecute.add(nextAction);

    data = await cubit.resolveAction(
      action: actionsToExecute,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
