import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/features/location/model/LatLong.dart';

class CaptureLocationAction extends MiAction {
  static const String actionType = 'captureLocation';

  const CaptureLocationAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String result = action['result'];
    LatLong? location;
    try {
      location = await cubit.locationRepository?.captureLocation();
    } catch (e) {
      location = null;
    }
    updateValue(
      key: result,
      value: location?.toMap(),
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
