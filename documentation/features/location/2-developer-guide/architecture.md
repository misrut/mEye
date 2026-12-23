# Architecture: Repositories

The location feature is built on the **ILocationRepository** (active). The delivery repository (IDeliveryRepository) lives in misrut-commerce (docs/delivery/delivery.md).

## ILocationRepository (Active)

Wraps Geolocator with permission and status management.

**Key methods:**
- `checkPermission()` — current permission level (denied, whileInUse, always, etc.)
- `requestPermission()` — prompt user for location access
- `requestPermissionAndUpdateStatus()` — request + determine final status in one call
- `isLocationEnabled()` — whether device has location services on
- `getCurrentPosition()` — capture current lat/long with platform-specific timeout (10s web, 20s mobile)
- `captureLocation()` — wrapped position capture with permission validation

**Streams:**
- `statusStream` → emits LocationStatus (enabled, disabled, permissionDenied, error)
- `statusPermissionStream` → emits LocationPermissionStatus (always, whileInUse, denied, etc.)

**Platform differences:**
- Web uses `WebSettings(timeLimit: Duration(seconds: 10))`
- Mobile uses `LocationSettings(timeLimit: Duration(seconds: 20))`

