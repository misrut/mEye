import 'dart:async';

import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/MiAction.dart';

class TimerAction extends MiAction {
  static const String actionType = 'timer';

  const TimerAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    int duration = resolve(action['duration'], cubit, data, widgetArgs);
    dynamic startAction =
        resolve(action['startAction'], cubit, data, widgetArgs);
    dynamic endAction = resolve(action['endAction'], cubit, data, widgetArgs);
    await cubit.invokeAction(
      action: startAction,
      stateData: data,
      widgetArgs: widgetArgs,
    );
    

    Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (timer.isActive && duration > 0) {
        await cubit.invokeAction(
          action: {
            "actionType": "updateData",
            "key": action['value'],
            "value": formatTime(duration).toString(),
          },
          stateData: data,
          widgetArgs: widgetArgs,
        );
        duration--;
      } else {
        timer.cancel();
        await cubit.invokeAction(
          action: {
            "actionType": "updateData",
            "key": action['value'],
            "value": "00:00"
          },
          stateData: data,
          widgetArgs: widgetArgs,
        );
        await cubit.invokeAction(
          action: endAction,
          stateData: data,
          widgetArgs: widgetArgs,
        );
      }
    });
    return data;
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;

    String formattedMinutes = minutes < 10 ? '0$minutes' : '$minutes';
    String formattedSeconds =
        remainingSeconds < 10 ? '0$remainingSeconds' : '$remainingSeconds';

    return '$formattedMinutes:$formattedSeconds';
  }
}
