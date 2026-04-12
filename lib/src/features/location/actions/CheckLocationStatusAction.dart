import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/location/repositories/ILocationRepository.dart';

class CheckLocationStatusAction extends MiAction {
  static const String actionType = 'checkLocationStatus';

  const CheckLocationStatusAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String result = action['result'];
    LocationStatus? locationStatus;
    try {
      locationStatus =
          await cubit.locationRepository?.determineLocationStatus();
    } catch (e) {
      locationStatus = null;
    }
    updateValue(
      key: result,
      value: locationStatus?.name.toString(),
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
