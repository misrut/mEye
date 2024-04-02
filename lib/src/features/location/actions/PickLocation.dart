import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class PickLocationAction extends MiAction {
  static const String actionType = 'pickLocation';

  const PickLocationAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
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
