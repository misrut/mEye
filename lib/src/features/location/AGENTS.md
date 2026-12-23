# Location & Delivery — rules

Load when: editing location tracking or delivery workflow.

Real-time location tracking via the abstract ILocationRepository. Delivery workflow code (IDeliveryRepository, AcceptOrderAction, MarkAsDeliveredAction) moved to misrut_commerce (lib/src/delivery/).

## Conventions

- **Models:** LatLong (coordinate pair with toMap/copyWith), LocationPermissionStatus (denied/deniedForever/whileInUse/always/unableToDetermine), LocationStatus (uninitialized/enabled/disabled/permissionDenied/error).
- **Action dispatch:** CaptureLocationAction, CheckLocationStatusAction, PickLocationAction; each defines static actionType constant.
- **Repository:** ILocationRepository (wraps Geolocator for permissions/position capture; exposes statusStream, statusPermissionStream).
- **Platform variations:** Web uses WebSettings (10s timeout); mobile uses LocationSettings (20s timeout). Merchant app requires LocationPermissionStatus.always; consumer accepts whileInUse.

## Reference docs

See documentation/features/location.md for permission flow details and location capture. Delivery patterns: misrut-commerce docs/delivery/delivery.md.
