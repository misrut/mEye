# Location & Delivery — rules

Load when: editing location tracking or delivery workflow.

Real-time location tracking and delivery workflows via two parallel, independent bloc hierarchies (LocationBloc, DeliveryBloc in separate subfolders) plus abstract repositories. Currently commented out; architectural reference for dual-bloc coordination pattern.

## Conventions

- **Dual bloc architecture:** LocationBloc (location_bloc/) tracks GPS permissions/service status; DeliveryBloc (delivery_bloc/) manages order count and background location emission. Kept separate because delivery is use-case-specific while location is platform-agnostic.
- **Models:** LatLong (coordinate pair with toMap/copyWith), LocationPermissionStatus (denied/deniedForever/whileInUse/always/unableToDetermine), LocationStatus (uninitialized/enabled/disabled/permissionDenied/error).
- **Action dispatch:** AcceptOrderAction, CaptureLocationAction, CheckLocationStatusAction, MarkAsDeliveredAction, PickLocationAction; each defines static actionType constant.
- **Repository split:** ILocationRepository (wraps Geolocator for permissions/position capture; exposes statusStream, statusPermissionStream), IDeliveryRepository (composes location + API + user repos; manages orderCount lifecycle).
- **Platform variations:** Web uses WebSettings (10s timeout); mobile uses LocationSettings (20s timeout). Merchant app requires LocationPermissionStatus.always; consumer accepts whileInUse.

## Reference docs

See documentation/features/location.md for bloc lifecycle (appStarted → checkPermission → initLocation), permission flow details, background service integration, and order acceptance/delivery mark patterns.
