import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

class MapPageLayout extends PageLayout {
  final Param<Widget, Map> bottomSheet =
      const Param('bottomSheet', requiresBuild: true);
  final Param<Widget, Map> sideSheet =
      const Param('sideSheet', requiresBuild: true);
  final Param<Widget, Map> headerLeadingButton =
      const Param('headerLeadingButton', requiresBuild: true);
  final Param<List, List> onMapCreated = const Param('onMapCreated');
  final Param<Map, Map> orderData = const Param('orderData');

  static const String componentName = 'mapPageLayout';
  static const String typeValue = 'map';
  @override
  String get getComponentName => componentName;

  const MapPageLayout({
    super.key,
    required super.componentConfig,
  });

  const MapPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  Widget responsiveSizedBox({required Widget child}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double width = constraints.maxWidth;
        return SizedBox(
          width: width,
          child: child,
        );
      },
    );
  }

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    Map? resolveOrderData = resolveParam(orderData);
    return BlocBuilder<MapCubit, MiState>(
      bloc: cubit as MapCubit,
      builder: (context, state) {
        return ResponsiveBuilder(
          builder: (context, constraints, layoutType) {
            double sideBar = 0;
            double mapSection = 0;
            switch (layoutType) {
              case LayoutType.extraLarge ||
                    LayoutType.large ||
                    LayoutType.expanded:
                sideBar = constraints.maxWidth * 0.25;
                mapSection = constraints.maxWidth - sideBar;
                return _buildMediumView(
                  state,
                  sideBar,
                  mapSection,
                  resolveOrderData,
                );
              case LayoutType.medium:
                sideBar = constraints.maxWidth * 0.30;
                mapSection = constraints.maxWidth - sideBar;
                return _buildMediumView(
                    state, sideBar, mapSection, resolveOrderData);
              case LayoutType.compact:
                return _buildCompactView(state);
            }
          },
        );
      },
    );
  }

  Widget _buildMediumView(
      MiState state, double sideBar, double mapSection, Map? resolveOrderData) {
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: mapSection,
              child: _buildMap(state),
            ),
            SizedBox(
              width: sideBar,
              child: _buildSideBar(state),
            )
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 24, left: 24),
          child: resolveParam(headerLeadingButton),
        ),
      ],
    );
  }

  Widget _buildSideBar(MiState state) {
    return resolveParam(sideSheet) ?? const SizedBox.shrink();
  }

  Widget _buildCompactView(MiState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom:
                      resolveParam(bottomSheet, widgetArgs: widgetArgs) != null
                          ? constraints.maxHeight * 0.5
                          : 0),
              child: Stack(
                children: [
                  _buildMap(state),
                  _buildNoLocationOverlay(data: state.data['orderData'])
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24, left: 24),
              child: resolveParam(headerLeadingButton),
            ),
            resolveParam(bottomSheet, widgetArgs: widgetArgs) ??
                const SizedBox.shrink()
          ],
        );
      },
    );
  }

  GoogleMap _buildMap(MiState state) {
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        zoom: 14.4746,
        target: LatLng(19.0760, 72.8777),
      ),
      compassEnabled: false,
      onMapCreated: (GoogleMapController controller) {
        (cubit as MapCubit).onMapCreated(controller);
      },
      markers: _getMarkers(state),
      polylines: {
        Polyline(
          polylineId: const PolylineId("nav"),
          points: _getRoute(state),
          width: 7,
          color: CustomTheme.darkAccent,
          jointType: JointType.round,
          endCap: Cap.roundCap,
        ),
      },
    );
  }

  Widget _buildNoLocationOverlay({required Map? data}) {
    if ((data?["DELIVERY_BOY_STATUS"] != "Permanent") &&
        (data?["CUST_ORDER_STATUS"] == "Out For Delivery") &&
        (data?["CUST_ADDR_LAT"] == null ||
            (data?["MERCH_ADDR_LAT"] == null ||
                data?["DELIVERY_BOY_LAT"] == null))) {
      return _buildOverlayWidget(
        heading: Text(
          'Uh Oh!!',
          style: TextStyle(
            fontSize: 20,
            color: CustomTheme.accent,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        subText: (data?["MERCH_ADDR_LAT"] == null)
            ? Text(
                "Looks like ${data?["MERCH_NAME"]} is not sharing location therefore directions are unavailable.",
                style: TextStyle(
                  fontSize: 16,
                  color: CustomTheme.t1,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              )
            : (data?["DELIVERY_BOY_LAT"] == null)
                ? Text(
                    "Looks like ${data?["DELIVERY_BOY_FIRST_NAME"]} ${data?["DELIVERY_BOY_LAST_NAME"]} is not sharing location therefore directions are unavailable.",
                    style: TextStyle(
                      fontSize: 16,
                      color: CustomTheme.t1,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    "Looks like ${data?["USER_FIRST_NAME"]} ${data?["USER_LAST_NAME"]} is not sharing location therefore directions are unavailable.",
                    style: TextStyle(
                      fontSize: 16,
                      color: CustomTheme.t1,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
      );
    } else if (data?["DELIVERY_BOY_STATUS"] == "Permanent") {
      return _buildOverlayWidget(
        heading: Text(
          'This order cannot be tracked by misrut.',
          style: TextStyle(
            fontSize: 18,
            color: CustomTheme.accent,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        subText: Text(
          data?["DELIVERY_MSG"],
          style: TextStyle(
            fontSize: 16,
            color: CustomTheme.t1,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildOverlayWidget({
    required Widget? heading,
    required Widget? subText,
  }) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          color: CustomTheme.bgColor.withOpacity(0.8),
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 20,
        ),
        margin: const EdgeInsets.only(
          left: 24,
          right: 24,
          top: 125,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            heading ?? const SizedBox.shrink(),
            const SizedBox(height: 8),
            subText ?? const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Set<Marker> _getMarkers(MiState state) {
    Set<Marker> markers = {};
    List<Map> markersList =
        (cubit?.getData(key: "\${_MARKERS}", widgetArgs: widgetArgs) as List? ??
                [])
            .cast<Map>();
    if (markersList.isNotEmpty) {
      for (Map marker in markersList) {
        double? lat = resolve(marker['lat']);
        double? long = resolve(marker['long']);
        String id = resolve(marker['name']);
        double? markerHue = (resolve(marker['hue']));
        if (lat != null && long != null) {
          markers.add(
            Marker(
              markerId: MarkerId(
                id,
              ),
              infoWindow: InfoWindow(
                title: marker['info'],
              ),
              position: LatLng(lat, long),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                markerHue ?? BitmapDescriptor.hueRed,
              ),
            ),
          );
        }
      }
    }
    return markers;
  }

  List<LatLng> _getRoute(MiState state) {
    List<LatLng> route = [];
    dynamic resolvedRoute = resolve(state.data['_ROUTE']);
    if (state.data['_ROUTE'] != null) {
      route = convertWaypointsToLatLng(resolve(resolvedRoute['route']));
    }
    return route;
  }

  List<LatLng> convertWaypointsToLatLng(List<dynamic> waypoints) {
    List<LatLng> convertedList = [];
    List<dynamic> originalList = waypoints;
    convertedList = originalList.map((coord) {
      return LatLng(coord[0], coord[1]);
    }).toList();
    return convertedList;
  }
}
