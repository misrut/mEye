import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/location/model/LatLong.dart';

class CaptureLocationAction extends MiAction {
  static const String actionType = 'captureLocation';

  const CaptureLocationAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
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
