import 'dart:async';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/actions/FocusOnMarker.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/actions/FocusOnRoute.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/actions/SetMarkers.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/actions/SetROute.dart';

class MapCubit<T extends MiState> extends MiCubit<T> {
  static const String markerKey = "_MARKERS";
  static const String routeKey = "_ROUTE";

  late final GoogleMapController mapController;
  Timer? mapUpdateTimer;

  MapCubit({
    required super.context,
    T? initialState,
  }) : super(initialState ?? (MiState.init() as T));

  @override
  FutureOr<Map<String, dynamic>> invokeCustomAction(
      {required Map<String, dynamic> action,
      required Map<String, dynamic> data,
      required Map<String, dynamic>? widgetArgs}) {
    return data;
  }

  @override
  Map<String, MiAction>? getAdditionalActionProcessors() {
    Map<String, MiAction>? additionalActionProcessors = {
      SetMarkers.actionType: const SetMarkers(),
      SetRoute.actionType: const SetRoute(),
      FocusOnRoute.actionType: const FocusOnRoute(),
      FocusOnMarker.actionType: const FocusOnMarker(),
    };
    return additionalActionProcessors;
  }

  Future<void> onMapCreated(GoogleMapController controller) async {
    mapController = controller;
    await invokeAction(
      action: state.uiConfig['onMapCreated'],
      widgetArgs: null,
    );
    if (state.uiConfig['mapUpdateFrequency'] != null) {
      Map mapUpdateFrequency = state.uiConfig['mapUpdateFrequency'];
      mapUpdateTimer = Timer.periodic(
          Duration(seconds: mapUpdateFrequency['frequency'] ?? 60),
          (timer) async {
        if (!isClosed) {
          await invokeAction(
            action: mapUpdateFrequency['mapUpdateActions'],
            widgetArgs: null,
          );
        }
      });
    }
  }

  @override
  Future<void> close() async {
    super.close();
    mapController.dispose();
    mapUpdateTimer?.cancel();
  }
}
