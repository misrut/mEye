import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class FocusOnRoute extends MiAction {
  static const String actionType = 'focusOnRoute';

  const FocusOnRoute();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic route = DataUtil.getValue(
      key: "\${${MapCubit.routeKey}}",
      data: data,
      extraArgs: {},
      context: cubit.context,
    );
    List resolvedRoute = resolve(route['route'], cubit, data, widgetArgs);
    LatLng loc1 = LatLng(resolvedRoute.first[0], resolvedRoute.first[1]);
    LatLng loc2 = LatLng(resolvedRoute.last[0], resolvedRoute.last[1]);
    zoomOut(loc1, loc2, cubit as MapCubit);
    return data;
  }

  void zoomOut(LatLng? loc1, LatLng? loc2, MapCubit cubit) {
    double southWestLat = 0;
    double southWestLong = 0;
    double northEastLat = 0;
    double northEastLong = 0;

    LatLng? location1 = loc1;
    LatLng? location2 = loc2;

    if (location1 != null && location2 != null) {
      if (location1.latitude <= location2.latitude) {
        southWestLat = location1.latitude;
        northEastLat = location2.latitude;
      } else {
        northEastLat = location1.latitude;
        southWestLat = location2.latitude;
      }

      if (location1.longitude <= location2.longitude) {
        southWestLong = location1.longitude;
        northEastLong = location2.longitude;
      } else {
        northEastLong = location1.longitude;
        southWestLong = location2.longitude;
      }
      // setState(() {});
      Future.delayed(const Duration(seconds: 1)).then(
        (value) {
          cubit.mapController.animateCamera(
            CameraUpdate.newLatLngBounds(
              LatLngBounds(
                northeast: LatLng(
                  northEastLat,
                  northEastLong,
                ),
                southwest: LatLng(
                  southWestLat,
                  southWestLong,
                ),
              ),
              80.0,
            ),
          );
        },
      );
    }
  }
}
