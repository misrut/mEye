import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/features/location/repositories/ILocationRepository.dart';

class CheckLocationStatusAction extends MiAction {
  static const String actionType = 'checkLocationStatus';

  const CheckLocationStatusAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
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
