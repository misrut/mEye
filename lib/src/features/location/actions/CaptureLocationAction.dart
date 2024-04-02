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
    LatLong? location = await cubit.locationRepository?.captureLocation();
    updateValue(
      key: result,
      value: location?.toMap(),
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
