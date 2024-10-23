import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class PickLocationAction extends MiAction {
  static const String actionType = 'pickLocation';

  const PickLocationAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String result = action['result'];
    String? initialLat = action['initialLat'];
    String? initialLong = action['initialLong'];
    data = await cubit.resolveAction(
      action: [
        {
            "actionType": "navigate",
            "navigationType": "push",
            "pageName": "location-picker",
            "pageArgs": {
                "lat": initialLat,
                "long": initialLong
            },
            "popDataKey": result,
        },
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
