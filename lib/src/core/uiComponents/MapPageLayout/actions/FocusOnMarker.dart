import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class FocusOnMarker extends MiAction {
  static const String actionType = "focusOnMarker";

  const FocusOnMarker();

  Map? findMarkerByName(List markers, String markerName) {
    try {
      return markers.firstWhere((marker) => marker["name"] == markerName);
    } catch (e) {
      return null;
    }
  }

  void _zoomInMarker(
    Map marker,
    MapCubit cubit,
    Map<String, dynamic> data,
    Map<String, dynamic>? widgetArgs,
  ) {
    double lat = resolve(marker['lat'], cubit, data, widgetArgs);
    double long = resolve(marker['long'], cubit, data, widgetArgs);
    Future.delayed(const Duration(seconds: 1)).then((value) {
      cubit.mapController.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(lat, long), 14),
      );
    });
  }

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic markerList = DataUtil.getValue(
      key: "\${${MapCubit.markerKey}}",
      data: data,
      extraArgs: {},
      context: cubit.context,
    );
    if ((markerList as List).isNotEmpty) {
      String markerName = action['markerName'];
      Map? marker = findMarkerByName(markerList, markerName);
      if (marker != null) {
        _zoomInMarker(marker, cubit as MapCubit, data, widgetArgs);
      }
    }
    return data;
  }
}
